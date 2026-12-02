import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gestopago_core/gestopago_core.dart';
import 'package:provider/provider.dart';

class WebRegistroScreen extends StatefulWidget {
  const WebRegistroScreen({super.key});

  @override
  State<WebRegistroScreen> createState() => _WebRegistroScreenState();
}

class _WebRegistroScreenState extends State<WebRegistroScreen> {
  int _currentStep = 0;

  // Paso 1: Personales
  final _nombreCtrl = TextEditingController();
  final _segundoNombreCtrl = TextEditingController();
  final _paternoCtrl = TextEditingController();
  final _maternoCtrl = TextEditingController();
  final _curpCtrl = TextEditingController();
  final _rfcCtrl = TextEditingController();
  DateTime? _fechaNacimiento;
  final _fechaNacimientoCtrl = TextEditingController();
  final _fechaFieldKey = GlobalKey<FormFieldState<String>>();
  String _sexo = 'H';
  String _estadoCivil = 'Soltero(a)';
  final _nacionalidadCtrl = TextEditingController(text: 'Mexicana');

  // Paso 2: Domicilio y Contacto
  final _calleCtrl = TextEditingController();
  final _numExtCtrl = TextEditingController();
  final _numIntCtrl = TextEditingController();
  final _coloniaCtrl = TextEditingController();
  final _municipioCtrl = TextEditingController();
  final _estadoCtrl = TextEditingController();
  final _cpCtrl = TextEditingController();
  final _paisCtrl = TextEditingController(text: 'México');
  String _paisSeleccionado = 'México';
  List<String> _paisesDisponibles = CountryService.paisesIniciales;
  final _telefonoCtrl = TextEditingController();
  final _telefonoAltCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  List<String> _estadosDisponibles = List<String>.from(PostalCodeService.estadosMexico);
  String? _estadoSeleccionado = 'Coahuila';
  List<String> _municipiosDisponibles = PostalCodeService.obtenerMunicipios('Coahuila');
  String? _municipioSeleccionado;
  List<String> _coloniasDisponibles = [];
  String? _coloniaSeleccionada;
  bool _buscandoCp = false;
  bool _cpEncontrado = false;

  // Paso 3: Laboral y Seguridad
  final _ocupacionCtrl = TextEditingController();
  final _empresaCtrl = TextEditingController();
  final _ingresoCtrl = TextEditingController();
  String? _rangoIngresoSeleccionado;
  static const Map<String, double> _rangosIngresoMensual = {
    'Menos de \$5,000 MXN': 4000.0,
    'Entre \$5,000 y \$10,000 MXN': 7500.0,
    'Entre \$10,000 y \$20,000 MXN': 15000.0,
    'Entre \$20,000 y \$35,000 MXN': 27500.0,
    'Entre \$35,000 y \$50,000 MXN': 42500.0,
    'Entre \$50,000 y \$100,000 MXN': 75000.0,
    'Más de \$100,000 MXN': 120000.0,
  };
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _obscurePassword = true;

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  final _formKey3 = GlobalKey<FormState>();

  Timer? _emailDebounce;
  bool _verificandoCorreo = false;
  bool? _correoDisponible;
  String? _ultimoCorreoVerificado;
  final _emailFieldKey = GlobalKey<FormFieldState<String>>();

  void _onEmailChanged(String valor) {
    _emailDebounce?.cancel();
    final correo = valor.trim().toLowerCase();
    final formatoValido = RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(correo);

    if (!formatoValido) {
      if (_verificandoCorreo || _correoDisponible != null) {
        setState(() {
          _verificandoCorreo = false;
          _correoDisponible = null;
          _ultimoCorreoVerificado = null;
        });
      }
      return;
    }

    if (_ultimoCorreoVerificado == correo && _correoDisponible != null) {
      return;
    }

    setState(() {
      _verificandoCorreo = true;
      _correoDisponible = null;
    });

    _emailDebounce = Timer(const Duration(milliseconds: 450), () async {
      await _verificarCorreoEnServidor(correo);
    });
  }

  Future<bool> _verificarCorreoEnServidor(String correo) async {
    final limpio = correo.trim().toLowerCase();
    final disponible = await context.read<AuthProvider>().verificarCorreoDisponible(limpio);
    if (!mounted) return disponible;
    if (_emailCtrl.text.trim().toLowerCase() == limpio) {
      setState(() {
        _verificandoCorreo = false;
        _correoDisponible = disponible;
        _ultimoCorreoVerificado = limpio;
      });
      _emailFieldKey.currentState?.validate();
    }
    return disponible;
  }


  @override
  void initState() {
    super.initState();
    _cargarPaises();
  }

  Future<void> _cargarPaises() async {
    final paises = await CountryService.obtenerPaises();
    if (!mounted) return;
    setState(() {
      _paisesDisponibles = paises;
    });
  }

  @override
  void dispose() {
    _emailDebounce?.cancel();
    _nombreCtrl.dispose();
    _segundoNombreCtrl.dispose();
    _paternoCtrl.dispose();
    _maternoCtrl.dispose();
    _curpCtrl.dispose();
    _rfcCtrl.dispose();
    _fechaNacimientoCtrl.dispose();
    _nacionalidadCtrl.dispose();
    _calleCtrl.dispose();
    _numExtCtrl.dispose();
    _numIntCtrl.dispose();
    _coloniaCtrl.dispose();
    _municipioCtrl.dispose();
    _estadoCtrl.dispose();
    _cpCtrl.dispose();
    _paisCtrl.dispose();
    _telefonoCtrl.dispose();
    _telefonoAltCtrl.dispose();
    _emailCtrl.dispose();
    _ocupacionCtrl.dispose();
    _empresaCtrl.dispose();
    _ingresoCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _buscarCodigoPostal(String cp) async {
    final cleanCp = cp.trim();
    if (cleanCp.length != 5) return;

    setState(() => _buscandoCp = true);

    try {
      final info = await PostalCodeService.consultarCodigoPostal(cleanCp);
      if (!mounted) return;

      if (info != null) {
        setState(() {
          _cpEncontrado = true;
          if (info.pais.isNotEmpty) {
            if (!_paisesDisponibles.contains(info.pais)) {
              _paisesDisponibles.insert(0, info.pais);
            }
            _paisSeleccionado = info.pais;
          }
          _paisCtrl.text = _paisSeleccionado;

          // Mostrar únicamente el Estado, Municipio y Colonias que pertenecen a este Código Postal
          _estadosDisponibles = info.estado.isNotEmpty
              ? [info.estado]
              : List<String>.from(PostalCodeService.estadosMexico);
          _estadoSeleccionado = info.estado.isNotEmpty ? info.estado : null;
          _estadoCtrl.text = info.estado;

          _municipiosDisponibles = info.municipios.isNotEmpty
              ? List<String>.from(info.municipios)
              : (info.municipio.isNotEmpty ? [info.municipio] : []);
          _municipioSeleccionado = info.municipio.isNotEmpty
              ? info.municipio
              : (_municipiosDisponibles.isNotEmpty ? _municipiosDisponibles.first : null);
          _municipioCtrl.text = _municipioSeleccionado ?? '';

          _coloniasDisponibles = List<String>.from(info.colonias);
          if (info.colonias.isNotEmpty) {
            _coloniaSeleccionada = info.colonias.first;
            _coloniaCtrl.text = info.colonias.first;
          } else {
            _coloniaSeleccionada = null;
            _coloniaCtrl.clear();
          }
        });
        AppNotification.showSuccess(
          context,
          message: 'Ubicación encontrada: ${info.municipio}, ${info.estado}',
        );
      } else {
        setState(() {
          _cpEncontrado = false;
          _estadosDisponibles = List<String>.from(PostalCodeService.estadosMexico);
          _coloniasDisponibles = [];
          _coloniaSeleccionada = null;
        });
        AppNotification.showInfo(
          context,
          message: 'No se encontraron datos automáticos para el C.P. Ingresa tus datos manualmente.',
        );
      }
    } catch (_) {
      // Manejo silencioso de error para no bloquear al usuario
    } finally {
      if (mounted) {
        setState(() => _buscandoCp = false);
      }
    }
  }

  Future<void> _onContinuar() async {
    if (_currentStep == 0) {
      final hayVacios = _nombreCtrl.text.trim().isEmpty ||
          _paternoCtrl.text.trim().isEmpty ||
          _maternoCtrl.text.trim().isEmpty ||
          _curpCtrl.text.trim().isEmpty ||
          _rfcCtrl.text.trim().isEmpty ||
          _nacionalidadCtrl.text.trim().isEmpty ||
          _fechaNacimiento == null;

      if (hayVacios) {
        _formKey1.currentState?.validate();
        AppNotification.showInfo(context, message: 'Completa los datos para continuar.');
        return;
      }

      if (!_formKey1.currentState!.validate()) {
        AppNotification.showWarning(context, message: 'Verifica que los datos ingresados tengan el formato correcto.');
        return;
      }

      final hoy = DateTime.now();
      final edad = hoy.year - _fechaNacimiento!.year - ((hoy.month < _fechaNacimiento!.month || (hoy.month == _fechaNacimiento!.month && hoy.day < _fechaNacimiento!.day)) ? 1 : 0);
      if (edad < 18) {
        AppNotification.showWarning(context, message: 'Debes tener al menos 18 años para registrarte.');
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      final hayVacios = _emailCtrl.text.trim().isEmpty ||
          _telefonoCtrl.text.trim().isEmpty ||
          _cpCtrl.text.trim().isEmpty ||
          (_estadoSeleccionado == null && _estadoCtrl.text.trim().isEmpty) ||
          _municipioCtrl.text.trim().isEmpty ||
          _coloniaCtrl.text.trim().isEmpty ||
          _calleCtrl.text.trim().isEmpty ||
          _numExtCtrl.text.trim().isEmpty;

      if (hayVacios) {
        _formKey2.currentState?.validate();
        AppNotification.showInfo(context, message: 'Completa los datos para continuar.');
        return;
      }

      if (!_formKey2.currentState!.validate()) {
        AppNotification.showWarning(context, message: 'Verifica que los datos ingresados tengan el formato correcto.');
        return;
      }

      final correoActual = _emailCtrl.text.trim().toLowerCase();
      final disponible = (_ultimoCorreoVerificado == correoActual && _correoDisponible != null)
          ? _correoDisponible!
          : await _verificarCorreoEnServidor(correoActual);
      if (!mounted) return;
      if (!disponible) {
        AppNotification.showError(context, message: 'Este correo electrónico ya está registrado. Usa otro correo.');
        return;
      }
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      final hayVaciosPaso3 = _ocupacionCtrl.text.trim().isEmpty ||
          _empresaCtrl.text.trim().isEmpty ||
          _ingresoCtrl.text.trim().isEmpty ||
          _passwordCtrl.text.isEmpty ||
          _confirmPasswordCtrl.text.isEmpty;

      if (hayVaciosPaso3) {
        _formKey3.currentState?.validate();
        AppNotification.showInfo(context, message: 'Completa los datos para continuar.');
        return;
      }

      final v1 = _formKey1.currentState?.validate() ?? true;
      final v2 = _formKey2.currentState?.validate() ?? true;
      final v3 = _formKey3.currentState?.validate() ?? true;

      if (!v1) {
        setState(() => _currentStep = 0);
        AppNotification.showWarning(context, message: 'Verifica que los datos ingresados tengan el formato correcto.');
        return;
      }
      if (!v2) {
        setState(() => _currentStep = 1);
        AppNotification.showWarning(context, message: 'Verifica que los datos ingresados tengan el formato correcto.');
        return;
      }
      if (!v3) {
        AppNotification.showWarning(context, message: 'Verifica que los datos ingresados tengan el formato correcto.');
        return;
      }

      if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
        AppNotification.showWarning(context, message: 'Las contraseñas no coinciden.');
        return;
      }
      _enviarRegistro();
    }
  }

  void _enviarRegistro() async {
    final authProvider = context.read<AuthProvider>();

    final formattedDate = _fechaNacimiento != null
        ? '${_fechaNacimiento!.year.toString().padLeft(4, '0')}-${_fechaNacimiento!.month.toString().padLeft(2, '0')}-${_fechaNacimiento!.day.toString().padLeft(2, '0')}'
        : '1995-01-01';

    final request = ClienteRegistroRequest(
      nombre: _nombreCtrl.text.trim(),
      segundoNombre: _segundoNombreCtrl.text.trim().isEmpty ? null : _segundoNombreCtrl.text.trim(),
      apellidoPaterno: _paternoCtrl.text.trim(),
      apellidoMaterno: _maternoCtrl.text.trim(),
      fechaNacimiento: formattedDate,
      curp: _curpCtrl.text.trim().toUpperCase(),
      rfc: _rfcCtrl.text.trim().toUpperCase(),
      sexo: _sexo,
      nacionalidad: _nacionalidadCtrl.text.trim().isEmpty ? 'Mexicana' : _nacionalidadCtrl.text.trim(),
      estadoCivil: _estadoCivil,
      email: _emailCtrl.text.trim(),
      telefonoMovil: _telefonoCtrl.text.trim(),
      telefonoAlternativo: _telefonoAltCtrl.text.trim().isEmpty ? null : _telefonoAltCtrl.text.trim(),
      ocupacion: _ocupacionCtrl.text.trim(),
      empresa: _empresaCtrl.text.trim(),
      ingresoMensual: double.tryParse(_ingresoCtrl.text.trim()) ?? 0.0,
      password: _passwordCtrl.text,
      domicilio: DomicilioData(
        calle: _calleCtrl.text.trim(),
        numeroExterior: _numExtCtrl.text.trim(),
        numeroInterior: _numIntCtrl.text.trim().isEmpty ? null : _numIntCtrl.text.trim(),
        colonia: _coloniaCtrl.text.trim(),
        municipio: _municipioCtrl.text.trim(),
        estado: _estadoSeleccionado ?? _estadoCtrl.text.trim(),
        codigoPostal: _cpCtrl.text.trim(),
        pais: _paisCtrl.text.trim().isEmpty ? 'México' : _paisCtrl.text.trim(),
      ),
    );

    final resultado = await authProvider.registrarCliente(request);

    if (!mounted) return;

    if (resultado != null) {
      AppNotification.showSuccess(context, message: '¡Registro exitoso!');
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 28),
              SizedBox(width: 10),
              Text('¡Registro Exitoso!'),
            ],
          ),
          content: Text(
            'Tu cuenta digital ha sido abierta con éxito.\nNúmero de Cuenta: $resultado\n\nYa puedes iniciar sesión con tu correo ${_emailCtrl.text.trim()} y contraseña.',
            style: const TextStyle(height: 1.4),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Ir al Portal de Acceso'),
            ),
          ],
        ),
      );
    } else {
      final msg = (authProvider.errorMessage ?? 'Error al registrar cliente')
          .replaceAll('datos.', '')
          .replaceAll(';', '\n• ');
      AppNotification.showError(context, message: msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // Fondo corporativo Verde Bosque Profundo consistente con el Login
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.sage.withValues(alpha: 0.14)),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -70,
            child: IgnorePointer(
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent.withValues(alpha: 0.08)),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.30),
                        blurRadius: 38,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        children: [
                          ClipPath(
                            clipper: _RegistroHeaderWaveClipper(),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(34, 28, 30, 50),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppColors.primary, AppColors.primaryLight],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(13),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                                    ),
                                    child: const Icon(
                                      Icons.account_balance_wallet_rounded,
                                      color: AppColors.accentLight,
                                      size: 29,
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Apertura de Cuenta Digital',
                                          style: TextStyle(
                                            fontSize: 25,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Text(
                                          'GestoPago · Completa los 3 pasos para activar tu cuenta segura',
                                          style: TextStyle(fontSize: 14.5, color: AppColors.accent),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: BorderSide(color: AppColors.accent.withValues(alpha: 0.65), width: 1.3),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                                    ),
                                    onPressed: () => Navigator.of(context).pop(),
                                    icon: const Icon(Icons.arrow_back_rounded, size: 19),
                                    label: const Text(
                                      'Volver al Login',
                                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(painter: _RegistroHeaderWavePainter()),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(32, 8, 32, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                    Stepper(
                      physics: const NeverScrollableScrollPhysics(),
                      clipBehavior: Clip.none,
                      currentStep: _currentStep,
                      onStepTapped: null,
                      controlsBuilder: (context, details) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (_currentStep > 0) ...[
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
                                    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                                  ),
                                  onPressed: () => setState(() => _currentStep--),
                                  child: const Text('Atrás'),
                                ),
                                const SizedBox(width: 14),
                              ],
                              ElevatedButton(
                                onPressed: authProvider.isLoading ? null : _onContinuar,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                                child: authProvider.isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : Text(_currentStep == 2 ? 'Finalizar Apertura' : 'Siguiente Paso'),
                              ),
                            ],
                          ),
                        );
                      },
                      steps: [
                        Step(
                          title: const Text(
                            '1. Datos Personales',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          isActive: _currentStep >= 0,
                          state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                          content: Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Form(
                              key: _formKey1,
                            autovalidateMode: AutovalidateMode.disabled,
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _nombreCtrl,
                                        maxLength: 36,
                                        inputFormatters: AppInputFormatters.soloLetras,
                                        decoration: const InputDecoration(
                                          labelText: 'Primer Nombre *',
                                          prefixIcon: Icon(Icons.person_outline),
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El nombre es obligatorio';
                                          if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                          if (v.trim().length < 2 || v.trim().length > 36) return 'Debe tener entre 2 y 36 letras';
                                          if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s'-]+$").hasMatch(v.trim())) {
                                            return 'Solo debe contener letras y acentos';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _segundoNombreCtrl,
                                        maxLength: 36,
                                        inputFormatters: AppInputFormatters.soloLetras,
                                        decoration: const InputDecoration(
                                          labelText: 'Segundo Nombre (Opcional)',
                                          prefixIcon: Icon(Icons.person_outline),
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v != null && v.isNotEmpty) {
                                            if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                            if (v.trim().length < 2 || v.trim().length > 36) return 'Debe tener entre 2 y 36 letras';
                                            if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s'-]*$").hasMatch(v.trim())) {
                                              return 'Solo debe contener letras';
                                            }
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _paternoCtrl,
                                        maxLength: 25,
                                        inputFormatters: AppInputFormatters.soloLetras,
                                        decoration: const InputDecoration(
                                          labelText: 'Apellido Paterno *',
                                          prefixIcon: Icon(Icons.badge_outlined),
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El apellido paterno es obligatorio';
                                          if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                          if (v.trim().length < 3 || v.trim().length > 25) return 'Debe tener entre 3 y 25 letras';
                                          if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s'-]+$").hasMatch(v.trim())) {
                                            return 'Solo debe contener letras';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _maternoCtrl,
                                        maxLength: 25,
                                        inputFormatters: AppInputFormatters.soloLetras,
                                        decoration: const InputDecoration(
                                          labelText: 'Apellido Materno *',
                                          prefixIcon: Icon(Icons.badge_outlined),
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El apellido materno es obligatorio';
                                          if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                          if (v.trim().length < 3 || v.trim().length > 25) return 'Debe tener entre 3 y 25 letras';
                                          if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s'-]+$").hasMatch(v.trim())) {
                                            return 'Solo debe contener letras';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        key: _fechaFieldKey,
                                        controller: _fechaNacimientoCtrl,
                                        readOnly: true,
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        decoration: const InputDecoration(
                                          labelText: 'Fecha de Nacimiento *',
                                          hintText: 'DD/MM/AAAA',
                                          helperText: 'Debes ser mayor de 18 años',
                                          prefixIcon: Icon(Icons.calendar_today_outlined),
                                          suffixIcon: Icon(Icons.event_rounded, color: AppColors.primary),
                                        ),
                                        onTap: () async {
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: _fechaNacimiento ?? DateTime(2000, 1, 1),
                                            firstDate: DateTime(1930),
                                            lastDate: DateTime.now(),
                                          );
                                          if (picked != null) {
                                            setState(() {
                                              _fechaNacimiento = picked;
                                              _fechaNacimientoCtrl.text =
                                                  '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                                            });
                                          }
                                          _fechaFieldKey.currentState?.validate();
                                        },
                                        validator: (v) {
                                          if (_fechaNacimiento == null || v == null || v.trim().isEmpty) {
                                            return 'La fecha de nacimiento es obligatoria';
                                          }
                                          final hoy = DateTime.now();
                                          final edad = hoy.year -
                                              _fechaNacimiento!.year -
                                              ((hoy.month < _fechaNacimiento!.month ||
                                                      (hoy.month == _fechaNacimiento!.month && hoy.day < _fechaNacimiento!.day))
                                                  ? 1
                                                  : 0);
                                          if (edad < 18) {
                                            return 'Debes ser mayor de 18 años';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        isExpanded: true,
                                        initialValue: _sexo,
                                        decoration: const InputDecoration(
                                          labelText: 'Sexo *',
                                          prefixIcon: Icon(Icons.wc),
                                        ),
                                        items: const [
                                          DropdownMenuItem(value: 'H', child: Text('Hombre (H)')),
                                          DropdownMenuItem(value: 'M', child: Text('Mujer (M)')),
                                          DropdownMenuItem(value: 'X', child: Text('No Binario (X)')),
                                        ],
                                        onChanged: (val) => setState(() => _sexo = val ?? 'H'),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _nacionalidadCtrl,
                                        enabled: false,
                                        decoration: const InputDecoration(
                                          labelText: 'Nacionalidad *',
                                          prefixIcon: Icon(Icons.flag_outlined),
                                          suffixIcon: Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.textMuted),
                                          filled: true,
                                          fillColor: AppColors.surfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        isExpanded: true,
                                        initialValue: _estadoCivil,
                                        decoration: const InputDecoration(
                                          labelText: 'Estado Civil *',
                                          prefixIcon: Icon(Icons.favorite_outline),
                                        ),
                                        items: const [
                                          DropdownMenuItem(value: 'Soltero(a)', child: Text('Soltero(a)', overflow: TextOverflow.ellipsis)),
                                          DropdownMenuItem(value: 'Casado(a)', child: Text('Casado(a)', overflow: TextOverflow.ellipsis)),
                                          DropdownMenuItem(value: 'Divorciado(a)', child: Text('Divorciado(a)', overflow: TextOverflow.ellipsis)),
                                          DropdownMenuItem(value: 'Viudo(a)', child: Text('Viudo(a)', overflow: TextOverflow.ellipsis)),
                                          DropdownMenuItem(value: 'Unión Libre', child: Text('Unión Libre', overflow: TextOverflow.ellipsis)),
                                        ],
                                        onChanged: (val) => setState(() => _estadoCivil = val ?? 'Soltero(a)'),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _curpCtrl,
                                        textCapitalization: TextCapitalization.characters,
                                        maxLength: 18,
                                        inputFormatters: AppInputFormatters.alfanumericoMayusculas,
                                        decoration: const InputDecoration(
                                          labelText: 'CURP (18 caracteres) *',
                                          prefixIcon: Icon(Icons.credit_card),
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'La CURP es obligatoria';
                                          if (v.contains(' ')) return 'No debe contener espacios';
                                          if (v.trim().length != 18) return 'La CURP debe tener exactamente 18 caracteres';
                                          if (!RegExp(r'^[a-zA-Z]{4}\d{6}[hHmM][a-zA-Z]{5}[a-zA-Z0-9]\d$').hasMatch(v.trim())) {
                                            return 'Formato de CURP inválido';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _rfcCtrl,
                                        textCapitalization: TextCapitalization.characters,
                                        maxLength: 13,
                                        inputFormatters: AppInputFormatters.alfanumericoMayusculas,
                                        decoration: const InputDecoration(
                                          labelText: 'RFC (13 caracteres) *',
                                          prefixIcon: Icon(Icons.receipt_long),
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El RFC es obligatorio';
                                          if (v.contains(' ')) return 'No debe contener espacios';
                                          if (v.trim().length != 13) return 'El RFC debe tener exactamente 13 caracteres';
                                          if (!RegExp(r'^[a-zA-ZñÑ&]{4}\d{6}[a-zA-Z0-9]{3}$').hasMatch(v.trim())) {
                                            return 'Formato de RFC persona física inválido';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                        // PASO 2: DOMICILIO Y CONTACTO
                        Step(
                          title: const Text(
                            '2. Domicilio y Contacto',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          isActive: _currentStep >= 1,
                          state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                          content: Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Form(
                              key: _formKey2,
                            autovalidateMode: AutovalidateMode.disabled,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: TextFormField(
                                        key: _emailFieldKey,
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _emailCtrl,
                                        keyboardType: TextInputType.emailAddress,
                                        inputFormatters: AppInputFormatters.email,
                                        onChanged: _onEmailChanged,
                                        decoration: InputDecoration(
                                          labelText: 'Correo Electrónico *',
                                          prefixIcon: const Icon(Icons.email_outlined),
                                          suffixIcon: _verificandoCorreo
                                              ? const Padding(
                                                  padding: EdgeInsets.all(12),
                                                  child: SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child: CircularProgressIndicator(strokeWidth: 2),
                                                  ),
                                                )
                                              : (_correoDisponible == true
                                                  ? const Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 20)
                                                  : (_correoDisponible == false
                                                      ? const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20)
                                                      : null)),
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El correo es obligatorio';
                                          if (v.trim().length > 100) return 'Máximo 100 caracteres';
                                          if (!RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(v.trim())) {
                                            return 'Formato de correo electrónico inválido';
                                          }
                                          if (_ultimoCorreoVerificado == v.trim().toLowerCase() && _correoDisponible == false) {
                                            return 'Este correo electrónico ya está registrado';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      flex: 2,
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _telefonoCtrl,
                                        keyboardType: TextInputType.phone,
                                        maxLength: 10,
                                        inputFormatters: AppInputFormatters.soloDigitos,
                                        decoration: const InputDecoration(
                                          labelText: 'Teléfono Móvil *',
                                          prefixIcon: Icon(Icons.phone_outlined),
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El teléfono es obligatorio';
                                          if (!RegExp(r'^\d{10}$').hasMatch(v.trim())) {
                                            return 'Debe contener exactamente 10 dígitos numéricos';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      flex: 2,
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _telefonoAltCtrl,
                                        keyboardType: TextInputType.phone,
                                        maxLength: 10,
                                        inputFormatters: AppInputFormatters.soloDigitos,
                                        decoration: const InputDecoration(
                                          labelText: 'Teléfono Alternativo',
                                          prefixIcon: Icon(Icons.phone_iphone_outlined),
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v != null && v.trim().isNotEmpty) {
                                            if (!RegExp(r'^\d{10}$').hasMatch(v.trim())) {
                                              return 'Debe contener exactamente 10 dígitos numéricos';
                                            }
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, color: AppColors.primary, size: 22),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Domicilio',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Ingresa tu Código Postal (5 dígitos) para autocompletar Estado, Municipio y Colonia.',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _cpCtrl,
                                        keyboardType: TextInputType.number,
                                        maxLength: 5,
                                        inputFormatters: AppInputFormatters.soloDigitos,
                                        decoration: InputDecoration(
                                          labelText: 'Código Postal *',
                                          prefixIcon: const Icon(Icons.markunread_mailbox_outlined),
                                          counterText: '',
                                          suffixIcon: _buscandoCp
                                              ? const Padding(
                                                  padding: EdgeInsets.all(12.0),
                                                  child: SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child: CircularProgressIndicator(strokeWidth: 2),
                                                  ),
                                                )
                                              : IconButton(
                                                  icon: const Icon(Icons.search),
                                                  tooltip: 'Buscar Código Postal',
                                                  onPressed: () => _buscarCodigoPostal(_cpCtrl.text),
                                                ),
                                        ),
                                        onChanged: (val) {
                                          if (val.trim().length == 5) {
                                            _buscarCodigoPostal(val);
                                          } else if (_cpEncontrado) {
                                            setState(() {
                                              _cpEncontrado = false;
                                              _estadosDisponibles = List<String>.from(PostalCodeService.estadosMexico);
                                              _coloniasDisponibles = [];
                                              _coloniaSeleccionada = null;
                                              _coloniaCtrl.clear();
                                            });
                                          }
                                        },
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El C.P. es obligatorio';
                                          if (!RegExp(r'^\d{5}$').hasMatch(v.trim())) {
                                            return 'Debe contener exactamente 5 dígitos';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      flex: 1,
                                      child: DropdownButtonFormField<String>(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        isExpanded: true,
                                        key: ValueKey('pais_'),
                                        initialValue: _paisesDisponibles.contains(_paisSeleccionado)
                                            ? _paisSeleccionado
                                            : 'México',
                                        decoration: const InputDecoration(
                                          labelText: 'País *',
                                          prefixIcon: Icon(Icons.public),
                                        ),
                                        items: _paisesDisponibles.map((p) {
                                          return DropdownMenuItem(
                                            value: p,
                                            child: Text(p, overflow: TextOverflow.ellipsis),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(() {
                                              _paisSeleccionado = val;
                                              _paisCtrl.text = val;
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        isExpanded: true,
                                        key: ValueKey('estado_${_estadosDisponibles.length}_$_estadoSeleccionado'),
                                        initialValue: _estadosDisponibles.contains(_estadoSeleccionado)
                                            ? _estadoSeleccionado
                                            : null,
                                        decoration: const InputDecoration(
                                          labelText: 'Estado *',
                                          prefixIcon: Icon(Icons.map_outlined),
                                        ),
                                        items: _estadosDisponibles.map((est) {
                                          return DropdownMenuItem(value: est, child: Text(est, overflow: TextOverflow.ellipsis));
                                        }).toList(),
                                        onChanged: (val) {
                                          setState(() {
                                            _estadoSeleccionado = val;
                                            if (val != null) {
                                              _estadoCtrl.text = val;
                                              if (!_cpEncontrado) {
                                                final listadoMun = List<String>.from(PostalCodeService.obtenerMunicipios(val));
                                                _municipiosDisponibles = listadoMun;
                                                if (listadoMun.isNotEmpty) {
                                                  _municipioSeleccionado = listadoMun.first;
                                                  _municipioCtrl.text = listadoMun.first;
                                                } else {
                                                  _municipioSeleccionado = null;
                                                  _municipioCtrl.clear();
                                                }
                                              }
                                            }
                                          });
                                        },
                                        validator: (v) {
                                          if (v == null || v.isEmpty) return 'El estado es obligatorio';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _municipiosDisponibles.isNotEmpty
                                          ? DropdownButtonFormField<String>(
                                            autovalidateMode: AutovalidateMode.onUserInteraction,
                                            isExpanded: true,
                                              key: ValueKey('mun_${_estadoSeleccionado}_${_municipiosDisponibles.length}_${_municipioCtrl.text}'),
                                              initialValue: _municipiosDisponibles.contains(_municipioCtrl.text.trim())
                                                  ? _municipioCtrl.text.trim()
                                                  : (_municipiosDisponibles.contains(_municipioSeleccionado) ? _municipioSeleccionado : null),
                                              decoration: const InputDecoration(
                                                labelText: 'Municipio o Alcaldía *',
                                                prefixIcon: Icon(Icons.location_city_outlined),
                                              ),
                                              items: [
                                                ..._municipiosDisponibles.map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis))),
                                                if (!_cpEncontrado)
                                                  const DropdownMenuItem(value: '__MANUAL__', child: Text('Otro municipio (escribir manualmente)...', overflow: TextOverflow.ellipsis)),
                                              ],
                                              onChanged: (val) {
                                                if (val == '__MANUAL__') {
                                                  setState(() {
                                                    _municipiosDisponibles = [];
                                                    _municipioCtrl.clear();
                                                  });
                                                } else if (val != null) {
                                                  setState(() {
                                                    _municipioSeleccionado = val;
                                                    _municipioCtrl.text = val;
                                                  });
                                                }
                                              },
                                              validator: (v) {
                                                if (_municipioCtrl.text.trim().isEmpty) return 'El municipio es obligatorio';
                                                return null;
                                              },
                                            )
                                          : TextFormField(
                                              autovalidateMode: AutovalidateMode.onUserInteraction,
                                              controller: _municipioCtrl,
                                              inputFormatters: AppInputFormatters.soloLetras,
                                              decoration: InputDecoration(
                                                labelText: 'Municipio o Alcaldía *',
                                                prefixIcon: const Icon(Icons.location_city_outlined),
                                                suffixIcon: _municipioSeleccionado != null
                                                    ? IconButton(
                                                        icon: const Icon(Icons.refresh),
                                                        tooltip: 'Recargar catálogo',
                                                        onPressed: () {
                                                          if (_estadoSeleccionado != null) {
                                                            setState(() {
                                                              _municipiosDisponibles = List<String>.from(PostalCodeService.obtenerMunicipios(_estadoSeleccionado!));
                                                            });
                                                          }
                                                        },
                                                      )
                                                    : null,
                                              ),
                                              validator: (v) {
                                                if (v == null || v.trim().isEmpty) return 'El municipio es obligatorio';
                                                if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                                if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                                return null;
                                              },
                                            ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (_coloniasDisponibles.isNotEmpty) ...[
                                  DropdownButtonFormField<String>(
                                    autovalidateMode: AutovalidateMode.onUserInteraction,
                                    isExpanded: true,
                                    key: ValueKey('colonia_${_coloniasDisponibles.length}_${_coloniaCtrl.text}'),
                                    initialValue: _coloniasDisponibles.contains(_coloniaCtrl.text.trim())
                                        ? _coloniaCtrl.text.trim()
                                        : (_coloniasDisponibles.contains(_coloniaSeleccionada) ? _coloniaSeleccionada : null),
                                    decoration: const InputDecoration(
                                      labelText: 'Colonia (Catálogo según C.P.) *',
                                      prefixIcon: Icon(Icons.holiday_village_outlined),
                                    ),
                                    items: [
                                      ..._coloniasDisponibles.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))),
                                      const DropdownMenuItem(value: '__MANUAL__', child: Text('Otra colonia (escribir manualmente)...', overflow: TextOverflow.ellipsis)),
                                    ],
                                    onChanged: (val) {
                                      if (val == '__MANUAL__') {
                                        setState(() {
                                          _coloniasDisponibles = [];
                                          _coloniaCtrl.clear();
                                        });
                                      } else if (val != null) {
                                        setState(() {
                                          _coloniaSeleccionada = val;
                                          _coloniaCtrl.text = val;
                                        });
                                      }
                                    },
                                    validator: (v) {
                                      if (_coloniaCtrl.text.trim().isEmpty) return 'La colonia es obligatoria';
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ] else ...[
                                  TextFormField(
                                    autovalidateMode: AutovalidateMode.onUserInteraction,
                                    controller: _coloniaCtrl,
                                    inputFormatters: AppInputFormatters.domicilioTexto,
                                    decoration: InputDecoration(
                                      labelText: 'Colonia *',
                                      prefixIcon: const Icon(Icons.holiday_village_outlined),
                                      suffixIcon: _coloniaSeleccionada != null
                                          ? IconButton(
                                              icon: const Icon(Icons.refresh),
                                              tooltip: 'Recargar colonias del C.P.',
                                              onPressed: () {
                                                if (_cpCtrl.text.length == 5) _buscarCodigoPostal(_cpCtrl.text);
                                              },
                                            )
                                          : null,
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) return 'La colonia es obligatoria';
                                      if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                      if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _calleCtrl,
                                        inputFormatters: AppInputFormatters.domicilioTexto,
                                        decoration: const InputDecoration(
                                          labelText: 'Calle *',
                                          prefixIcon: Icon(Icons.home_outlined),
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'La calle es obligatoria';
                                          if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                          if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      flex: 1,
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _numExtCtrl,
                                        inputFormatters: AppInputFormatters.domicilioTexto,
                                        decoration: const InputDecoration(
                                          labelText: 'Núm Ext *',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'Obligatorio';
                                          if (v.trim().length > 20) return 'Máx 20 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      flex: 1,
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _numIntCtrl,
                                        inputFormatters: AppInputFormatters.domicilioTexto,
                                        decoration: const InputDecoration(
                                          labelText: 'Núm Int',
                                        ),
                                        validator: (v) {
                                          if (v != null && v.trim().length > 20) return 'Máx 20 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                        // PASO 3: LABORAL Y CONTRASEÑA
                        Step(
                          title: const Text(
                            '3. Información Financiera y Contraseña',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          isActive: _currentStep >= 2,
                          state: _currentStep > 2 ? StepState.complete : StepState.indexed,
                          content: Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Form(
                              key: _formKey3,
                            autovalidateMode: AutovalidateMode.disabled,
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Autocomplete<String>(
                                        initialValue: TextEditingValue(text: _ocupacionCtrl.text),
                                        optionsBuilder: (TextEditingValue textEditingValue) async {
                                          return await OccupationService.buscarOcupaciones(textEditingValue.text);
                                        },
                                        onSelected: (String selection) {
                                          _ocupacionCtrl.text = selection;
                                        },
                                        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                                          controller.addListener(() {
                                            if (_ocupacionCtrl.text != controller.text) {
                                              _ocupacionCtrl.text = controller.text;
                                            }
                                          });
                                          return TextFormField(
                                            autovalidateMode: AutovalidateMode.onUserInteraction,
                                            controller: controller,
                                            focusNode: focusNode,
                                            inputFormatters: AppInputFormatters.domicilioTexto,
                                            decoration: const InputDecoration(
                                              labelText: 'Ocupación *',
                                              prefixIcon: Icon(Icons.work_outline),
                                            ),
                                            validator: (v) {
                                              if (v == null || v.trim().isEmpty) return 'La ocupación es obligatoria';
                                              if (v.startsWith(' ') || v.endsWith(' ')) return 'No debe iniciar ni terminar con espacios';
                                              if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                              return null;
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _empresaCtrl,
                                        inputFormatters: AppInputFormatters.domicilioTexto,
                                        decoration: const InputDecoration(
                                          labelText: 'Empresa / Negocio *',
                                          prefixIcon: Icon(Icons.business_outlined),
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'La empresa es obligatoria';
                                          if (v.trim().length < 4 || v.trim().length > 100) return 'Debe tener entre 4 y 100 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        isExpanded: true,
                                        initialValue: _rangoIngresoSeleccionado,
                                        decoration: const InputDecoration(
                                          labelText: 'Ingreso Mensual (MXN) *',
                                          prefixIcon: Icon(Icons.attach_money),
                                        ),
                                        items: _rangosIngresoMensual.keys.map((rango) {
                                          return DropdownMenuItem(
                                            value: rango,
                                            child: Text(rango, overflow: TextOverflow.ellipsis),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          setState(() {
                                            _rangoIngresoSeleccionado = val;
                                            if (val != null && _rangosIngresoMensual.containsKey(val)) {
                                              _ingresoCtrl.text = _rangosIngresoMensual[val]!.toStringAsFixed(2);
                                            }
                                          });
                                        },
                                        validator: (v) {
                                          if (v == null || v.isEmpty) return 'Selecciona tu rango de ingreso mensual';
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _passwordCtrl,
                                        obscureText: _obscurePassword,
                                        inputFormatters: AppInputFormatters.password,
                                        decoration: InputDecoration(
                                          labelText: 'Contraseña de Acceso *',
                                          prefixIcon: const Icon(Icons.lock_outline),
                                          helperMaxLines: 2,
                                          suffixIcon: IconButton(
                                            icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                          ),
                                        ),
                                        validator: (v) {
                                          if (v == null || v.isEmpty) return 'La contraseña es obligatoria';
                                          if (v.length < 8) return 'Debe tener al menos 8 caracteres';
                                          if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Falta al menos una letra mayúscula (A-Z)';
                                          if (!RegExp(r'[a-z]').hasMatch(v)) return 'Falta al menos una letra minúscula (a-z)';
                                          if (!RegExp(r'\d').hasMatch(v)) return 'Falta al menos un número (0-9)';
                                          if (!RegExp(r'[@$!%*?&._\-#]').hasMatch(v)) {
                                            return 'Falta un carácter especial (@, \$, !, %, *, ?, &, ., _, -, #)';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        controller: _confirmPasswordCtrl,
                                        obscureText: _obscurePassword,
                                        inputFormatters: AppInputFormatters.password,
                                        decoration: const InputDecoration(
                                          labelText: 'Confirmar Contraseña *',
                                          prefixIcon: Icon(Icons.lock_reset),
                                        ),
                                        validator: (v) {
                                          if (v == null || v.isEmpty) return 'Por favor confirma la contraseña';
                                          if (v != _passwordCtrl.text) return 'Las contraseñas no coinciden';
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ],
                    ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegistroHeaderWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 24);
    path.cubicTo(
      size.width * 0.28,
      size.height + 10,
      size.width * 0.68,
      size.height - 44,
      size.width,
      size.height - 14,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _RegistroHeaderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final path = Path();
    path.moveTo(0, size.height - 24);
    path.cubicTo(
      size.width * 0.28,
      size.height + 10,
      size.width * 0.68,
      size.height - 44,
      size.width,
      size.height - 14,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
