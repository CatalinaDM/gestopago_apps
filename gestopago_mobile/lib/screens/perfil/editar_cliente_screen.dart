import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';

class EditarClienteScreen extends StatefulWidget {
  final ClientePerfil perfil;
  final Future<bool> Function(ClienteActualizaRequest request) onGuardar;
  final String titulo;

  const EditarClienteScreen({
    super.key,
    required this.perfil,
    required this.onGuardar,
    this.titulo = 'Actualizar Información',
  });

  @override
  State<EditarClienteScreen> createState() => _EditarClienteScreenState();
}

class _EditarClienteScreenState extends State<EditarClienteScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _segundoNombreCtrl;
  late final TextEditingController _paternoCtrl;
  late final TextEditingController _maternoCtrl;
  late final TextEditingController _fechaNacCtrl;
  late final TextEditingController _nacionalidadCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _telMovilCtrl;
  late final TextEditingController _telAltCtrl;
  late final TextEditingController _ocupacionCtrl;
  late final TextEditingController _empresaCtrl;
  late final TextEditingController _ingresoCtrl;

  late final TextEditingController _calleCtrl;
  late final TextEditingController _numExtCtrl;
  late final TextEditingController _numIntCtrl;
  late final TextEditingController _coloniaCtrl;
  late final TextEditingController _municipioCtrl;
  late final TextEditingController _estadoCtrl;
  late final TextEditingController _cpCtrl;
  late final TextEditingController _paisCtrl;

  late String _sexo;
  late String _estadoCivil;
  bool _guardando = false;

  static const _estadosCiviles = [
    'Soltero(a)',
    'Casado(a)',
    'Unión libre',
    'Divorciado(a)',
    'Viudo(a)',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.perfil;
    final d = p.domicilio;

    _nombreCtrl = TextEditingController(text: p.nombre);
    _segundoNombreCtrl = TextEditingController(text: p.segundoNombre ?? '');
    _paternoCtrl = TextEditingController(text: p.apellidoPaterno);
    _maternoCtrl = TextEditingController(text: p.apellidoMaterno);
    _fechaNacCtrl = TextEditingController(text: p.fechaNacimiento ?? '');
    _nacionalidadCtrl = TextEditingController(text: p.nacionalidad ?? 'Mexicana');
    _emailCtrl = TextEditingController(text: p.email);
    _telMovilCtrl = TextEditingController(text: p.telefonoMovil ?? '');
    _telAltCtrl = TextEditingController(text: p.telefonoAlternativo ?? '');
    _ocupacionCtrl = TextEditingController(text: p.ocupacion ?? '');
    _empresaCtrl = TextEditingController(text: p.empresa ?? '');
    _ingresoCtrl = TextEditingController(
      text: p.ingresoMensual != null ? p.ingresoMensual!.toStringAsFixed(2) : '',
    );

    _calleCtrl = TextEditingController(text: d?.calle ?? '');
    _numExtCtrl = TextEditingController(text: d?.numExterior ?? '');
    _numIntCtrl = TextEditingController(text: d?.numInterior ?? '');
    _coloniaCtrl = TextEditingController(text: d?.colonia ?? '');
    _municipioCtrl = TextEditingController(text: d?.municipio ?? '');
    _estadoCtrl = TextEditingController(text: d?.estado ?? '');
    _cpCtrl = TextEditingController(text: d?.codigoPostal ?? '');
    _paisCtrl = TextEditingController(text: d?.pais ?? 'México');

    final sexoRaw = (p.sexo ?? 'H').toUpperCase();
    _sexo = (sexoRaw == 'H' || sexoRaw == 'M' || sexoRaw == 'X') ? sexoRaw : 'H';

    final ecRaw = p.estadoCivil ?? 'Soltero(a)';
    _estadoCivil = _estadosCiviles.contains(ecRaw) ? ecRaw : _estadosCiviles.first;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _segundoNombreCtrl.dispose();
    _paternoCtrl.dispose();
    _maternoCtrl.dispose();
    _fechaNacCtrl.dispose();
    _nacionalidadCtrl.dispose();
    _emailCtrl.dispose();
    _telMovilCtrl.dispose();
    _telAltCtrl.dispose();
    _ocupacionCtrl.dispose();
    _empresaCtrl.dispose();
    _ingresoCtrl.dispose();
    _calleCtrl.dispose();
    _numExtCtrl.dispose();
    _numIntCtrl.dispose();
    _coloniaCtrl.dispose();
    _municipioCtrl.dispose();
    _estadoCtrl.dispose();
    _cpCtrl.dispose();
    _paisCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final inicial = DateTime.tryParse(_fechaNacCtrl.text) ?? DateTime(1995, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(1920),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
    );
    if (picked != null) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      _fechaNacCtrl.text = '$y-$m-$d';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ingreso = double.tryParse(_ingresoCtrl.text.trim()) ?? 0.0;
    if (ingreso <= 0) {
      AppNotification.showWarning(context, message: 'El ingreso mensual debe ser mayor a cero');
      return;
    }

    setState(() => _guardando = true);
    final req = ClienteActualizaRequest(
      id: widget.perfil.id,
      nombre: _nombreCtrl.text,
      segundoNombre: _segundoNombreCtrl.text,
      apellidoPaterno: _paternoCtrl.text,
      apellidoMaterno: _maternoCtrl.text,
      fechaNacimiento: _fechaNacCtrl.text,
      sexo: _sexo,
      nacionalidad: _nacionalidadCtrl.text,
      estadoCivil: _estadoCivil,
      email: _emailCtrl.text,
      telefonoMovil: _telMovilCtrl.text,
      telefonoAlternativo: _telAltCtrl.text,
      ocupacion: _ocupacionCtrl.text,
      empresa: _empresaCtrl.text,
      ingresoMensual: ingreso,
      calle: _calleCtrl.text,
      numExterior: _numExtCtrl.text,
      numInterior: _numIntCtrl.text,
      colonia: _coloniaCtrl.text,
      municipio: _municipioCtrl.text,
      estado: _estadoCtrl.text,
      codigoPostal: _cpCtrl.text,
      pais: _paisCtrl.text,
    );

    final ok = await widget.onGuardar(req);
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.titulo)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.disabled,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Datos inmutables
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Campos inmutables por regla de negocio:',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'CURP: ${widget.perfil.curp ?? 'N/A'}\nRFC: ${widget.perfil.rfc ?? 'N/A'}',
                        style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: AppColors.primary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                _section('Datos Personales'),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nombreCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Mínimo 2 caracteres' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _segundoNombreCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Segundo Nombre (opcional)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _paternoCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Apellido Paterno *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Mínimo 2 caracteres' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _maternoCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Apellido Materno *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Mínimo 2 caracteres' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fechaNacCtrl,
                  readOnly: true,
                  onTap: _seleccionarFecha,
                  decoration: const InputDecoration(
                    labelText: 'Fecha de Nacimiento *',
                    suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _sexo,
                  decoration: const InputDecoration(labelText: 'Sexo *'),
                  items: const [
                    DropdownMenuItem(value: 'H', child: Text('Hombre (H)')),
                    DropdownMenuItem(value: 'M', child: Text('Mujer (M)')),
                    DropdownMenuItem(value: 'X', child: Text('No binario (X)')),
                  ],
                  onChanged: (v) => setState(() => _sexo = v ?? 'H'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nacionalidadCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Nacionalidad *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _estadoCivil,
                  decoration: const InputDecoration(labelText: 'Estado Civil *'),
                  items: _estadosCiviles.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => _estadoCivil = v ?? _estadosCiviles.first),
                ),

                const SizedBox(height: 20),
                _section('Contacto e Información Laboral'),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _emailCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Correo Electrónico *'),
                  validator: (v) => v == null || !v.contains('@') ? 'Correo inválido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telMovilCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Teléfono Móvil (10 dígitos) *', counterText: ''),
                  validator: (v) => v == null || v.trim().length != 10 ? 'Exactamente 10 dígitos' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telAltCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Teléfono Alternativo (opcional)', counterText: ''),
                  validator: (v) => (v != null && v.trim().isNotEmpty && v.trim().length != 10)
                      ? 'Debe ser de 10 dígitos'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ocupacionCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Ocupación *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _empresaCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Empresa *'),
                  validator: (v) => v == null || v.trim().length < 4 ? 'Mínimo 4 caracteres' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ingresoCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Ingreso Mensual (MXN) *', prefixText: '\$ '),
                  validator: (v) {
                    final n = double.tryParse(v?.trim() ?? '');
                    if (n == null || n <= 0) return 'Ingresa un monto mayor a 0';
                    return null;
                  },
                ),

                const SizedBox(height: 20),
                _section('Domicilio'),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _calleCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Calle *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _numExtCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: const InputDecoration(labelText: 'No. Ext *'),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Obligatorio' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _numIntCtrl,
                        decoration: const InputDecoration(labelText: 'No. Int'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _coloniaCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Colonia *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cpCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: TextInputType.number,
                  maxLength: 5,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Código Postal (5 dígitos) *', counterText: ''),
                  validator: (v) => v == null || v.trim().length != 5 ? '5 dígitos' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _municipioCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Municipio / Alcaldía *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _estadoCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Estado *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _paisCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'País *'),
                  validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: _guardando ? null : _submit,
                  icon: _guardando
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save_rounded),
                  label: Text(_guardando ? 'Guardando...' : 'Guardar Cambios'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primary),
    );
  }
}
