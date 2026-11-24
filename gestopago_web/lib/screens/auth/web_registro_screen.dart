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
  String _sexo = 'H';

  // Paso 2: Domicilio y Contacto
  final _calleCtrl = TextEditingController();
  final _numExtCtrl = TextEditingController();
  final _coloniaCtrl = TextEditingController();
  final _municipioCtrl = TextEditingController();
  final _estadoCtrl = TextEditingController(text: 'Coahuila');
  final _cpCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // Paso 3: Laboral y Seguridad
  final _ocupacionCtrl = TextEditingController(text: 'Profesionista');
  final _empresaCtrl = TextEditingController(text: 'Empresa Web S.A.');
  final _ingresoCtrl = TextEditingController(text: '20000');
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _obscurePassword = true;

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  final _formKey3 = GlobalKey<FormState>();

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _segundoNombreCtrl.dispose();
    _paternoCtrl.dispose();
    _maternoCtrl.dispose();
    _curpCtrl.dispose();
    _rfcCtrl.dispose();
    _calleCtrl.dispose();
    _numExtCtrl.dispose();
    _coloniaCtrl.dispose();
    _municipioCtrl.dispose();
    _estadoCtrl.dispose();
    _cpCtrl.dispose();
    _telefonoCtrl.dispose();
    _emailCtrl.dispose();
    _ocupacionCtrl.dispose();
    _empresaCtrl.dispose();
    _ingresoCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _onContinuar() {
    if (_currentStep == 0) {
      final hayVacios = _nombreCtrl.text.trim().isEmpty ||
          _paternoCtrl.text.trim().isEmpty ||
          _maternoCtrl.text.trim().isEmpty ||
          _curpCtrl.text.trim().isEmpty ||
          _rfcCtrl.text.trim().isEmpty ||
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
          _calleCtrl.text.trim().isEmpty ||
          _numExtCtrl.text.trim().isEmpty ||
          _coloniaCtrl.text.trim().isEmpty ||
          _municipioCtrl.text.trim().isEmpty ||
          _cpCtrl.text.trim().isEmpty;

      if (hayVacios) {
        _formKey2.currentState?.validate();
        AppNotification.showInfo(context, message: 'Completa los datos para continuar.');
        return;
      }

      if (!_formKey2.currentState!.validate()) {
        AppNotification.showWarning(context, message: 'Verifica que los datos ingresados tengan el formato correcto.');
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
      email: _emailCtrl.text.trim(),
      telefonoMovil: _telefonoCtrl.text.trim(),
      ocupacion: _ocupacionCtrl.text.trim(),
      empresa: _empresaCtrl.text.trim(),
      ingresoMensual: double.tryParse(_ingresoCtrl.text.trim()) ?? 15000.0,
      password: _passwordCtrl.text,
      domicilio: DomicilioData(
        calle: _calleCtrl.text.trim(),
        numeroExterior: _numExtCtrl.text.trim(),
        colonia: _coloniaCtrl.text.trim(),
        municipio: _municipioCtrl.text.trim(),
        estado: _estadoCtrl.text.trim(),
        codigoPostal: _cpCtrl.text.trim(),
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Registro de Nuevo Cliente'),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person_add_outlined, color: AppColors.primary, size: 32),
                        ),
                        const SizedBox(width: 16),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Apertura de Cuenta Digital',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                            Text(
                              'Completa los datos requeridos. Cada campo incluye sus restricciones específicas.',
                              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 12),
                    Stepper(
                      physics: const NeverScrollableScrollPhysics(),
                      currentStep: _currentStep,
                      onStepTapped: (step) {
                        setState(() => _currentStep = step);
                      },
                      controlsBuilder: (context, details) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (_currentStep > 0) ...[
                                OutlinedButton(
                                  onPressed: () => setState(() => _currentStep--),
                                  child: const Text('Atrás'),
                                ),
                                const SizedBox(width: 16),
                              ],
                              ElevatedButton(
                                onPressed: authProvider.isLoading ? null : _onContinuar,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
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
                        // PASO 1: PERSONALES
                        Step(
                          title: const Text('1. Datos Personales'),
                          isActive: _currentStep >= 0,
                          state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                          content: Form(
                            key: _formKey1,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _nombreCtrl,
                                        maxLength: 36,
                                        decoration: const InputDecoration(
                                          labelText: 'Primer Nombre *',
                                          prefixIcon: Icon(Icons.person_outline),
                                          helperText: 'De 2 a 36 letras',
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El nombre es obligatorio';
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
                                        controller: _segundoNombreCtrl,
                                        maxLength: 36,
                                        decoration: const InputDecoration(
                                          labelText: 'Segundo Nombre (Opcional)',
                                          prefixIcon: Icon(Icons.person_outline),
                                          helperText: 'Opcional (si se ingresa, de 2 a 36 letras)',
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v != null && v.trim().isNotEmpty) {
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
                                        controller: _paternoCtrl,
                                        maxLength: 25,
                                        decoration: const InputDecoration(
                                          labelText: 'Apellido Paterno *',
                                          prefixIcon: Icon(Icons.badge_outlined),
                                          helperText: 'De 3 a 25 letras',
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El apellido paterno es obligatorio';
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
                                        controller: _maternoCtrl,
                                        maxLength: 25,
                                        decoration: const InputDecoration(
                                          labelText: 'Apellido Materno *',
                                          prefixIcon: Icon(Icons.badge_outlined),
                                          helperText: 'De 3 a 25 letras',
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El apellido materno es obligatorio';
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
                                      child: ListTile(
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          side: BorderSide(color: Colors.grey.shade300),
                                        ),
                                        title: Text(
                                          _fechaNacimiento == null
                                              ? 'Fecha de Nacimiento *'
                                              : 'Nacimiento: ${_fechaNacimiento!.day}/${_fechaNacimiento!.month}/${_fechaNacimiento!.year}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: _fechaNacimiento == null ? AppColors.textMuted : AppColors.textPrimary,
                                          ),
                                        ),
                                        subtitle: const Text('Debes ser mayor de 18 años', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                        trailing: const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                                        onTap: () async {
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: DateTime(2000, 1, 1),
                                            firstDate: DateTime(1930),
                                            lastDate: DateTime(2008),
                                          );
                                          if (picked != null) setState(() => _fechaNacimiento = picked);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        initialValue: _sexo,
                                        decoration: const InputDecoration(
                                          labelText: 'Sexo *',
                                          prefixIcon: Icon(Icons.wc),
                                          helperText: 'Selecciona tu opción',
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
                                        controller: _curpCtrl,
                                        textCapitalization: TextCapitalization.characters,
                                        maxLength: 18,
                                        decoration: const InputDecoration(
                                          labelText: 'CURP (18 caracteres) *',
                                          prefixIcon: Icon(Icons.credit_card),
                                          helperText: 'Formato oficial: AAAA000000HDFRRN01',
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'La CURP es obligatoria';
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
                                        controller: _rfcCtrl,
                                        textCapitalization: TextCapitalization.characters,
                                        maxLength: 13,
                                        decoration: const InputDecoration(
                                          labelText: 'RFC (13 caracteres) *',
                                          prefixIcon: Icon(Icons.receipt_long),
                                          helperText: 'Formato oficial: AAAA000000XXX',
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El RFC es obligatorio';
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

                        // PASO 2: DOMICILIO Y CONTACTO
                        Step(
                          title: const Text('2. Domicilio y Contacto'),
                          isActive: _currentStep >= 1,
                          state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                          content: Form(
                            key: _formKey2,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _emailCtrl,
                                        keyboardType: TextInputType.emailAddress,
                                        decoration: const InputDecoration(
                                          labelText: 'Correo Electrónico *',
                                          prefixIcon: Icon(Icons.email_outlined),
                                          helperText: 'usuario@dominio.com (máximo 100 caracteres)',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El correo es obligatorio';
                                          if (v.trim().length > 100) return 'Máximo 100 caracteres';
                                          if (!RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(v.trim())) {
                                            return 'Formato de correo electrónico inválido';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _telefonoCtrl,
                                        keyboardType: TextInputType.phone,
                                        maxLength: 10,
                                        decoration: const InputDecoration(
                                          labelText: 'Teléfono Móvil *',
                                          prefixIcon: Icon(Icons.phone_outlined),
                                          helperText: 'Exactamente 10 dígitos numéricos',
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
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: TextFormField(
                                        controller: _calleCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Calle *',
                                          prefixIcon: Icon(Icons.home_outlined),
                                          helperText: 'De 2 a 100 caracteres',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'La calle es obligatoria';
                                          if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _numExtCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Núm Ext *',
                                          helperText: 'Máximo 20 caracteres',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El número es obligatorio';
                                          if (v.trim().length > 20) return 'Máximo 20 caracteres';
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
                                        controller: _coloniaCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Colonia *',
                                          prefixIcon: Icon(Icons.location_city_outlined),
                                          helperText: 'De 2 a 100 caracteres',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'La colonia es obligatoria';
                                          if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _municipioCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Municipio *',
                                          helperText: 'De 2 a 100 caracteres',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El municipio es obligatorio';
                                          if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _cpCtrl,
                                        keyboardType: TextInputType.number,
                                        maxLength: 5,
                                        decoration: const InputDecoration(
                                          labelText: 'C.P. *',
                                          helperText: '5 dígitos numéricos',
                                          counterText: '',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El C.P. es obligatorio';
                                          if (!RegExp(r'^\d{5}$').hasMatch(v.trim())) {
                                            return 'Debe contener exactamente 5 dígitos';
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

                        // PASO 3: LABORAL Y CONTRASEÑA
                        Step(
                          title: const Text('3. Información Financiera y Contraseña'),
                          isActive: _currentStep >= 2,
                          state: _currentStep > 2 ? StepState.complete : StepState.indexed,
                          content: Form(
                            key: _formKey3,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _ocupacionCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Ocupación *',
                                          prefixIcon: Icon(Icons.work_outline),
                                          helperText: 'De 2 a 100 caracteres',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'La ocupación es obligatoria';
                                          if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _empresaCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Empresa / Negocio *',
                                          prefixIcon: Icon(Icons.business_outlined),
                                          helperText: 'De 2 a 100 caracteres',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'La empresa es obligatoria';
                                          if (v.trim().length < 2 || v.trim().length > 100) return 'Debe tener entre 2 y 100 caracteres';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _ingresoCtrl,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          labelText: 'Ingreso Mensual (MXN) *',
                                          prefixIcon: Icon(Icons.attach_money),
                                          helperText: 'Monto mayor a \$0.00',
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'El ingreso es obligatorio';
                                          final val = double.tryParse(v.trim());
                                          if (val == null || val <= 0) return 'Ingresa un monto mayor a cero';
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
                                        controller: _passwordCtrl,
                                        obscureText: _obscurePassword,
                                        decoration: InputDecoration(
                                          labelText: 'Contraseña de Acceso *',
                                          prefixIcon: const Icon(Icons.lock_outline),
                                          helperText: 'Mínimo 8 caracteres: 1 mayúscula, 1 minúscula, 1 número y 1 símbolo (@\$!%*?&._-#)',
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
                                        controller: _confirmPasswordCtrl,
                                        obscureText: _obscurePassword,
                                        decoration: const InputDecoration(
                                          labelText: 'Confirmar Contraseña *',
                                          prefixIcon: Icon(Icons.lock_reset),
                                          helperText: 'Debe coincidir con la contraseña de acceso',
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
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
