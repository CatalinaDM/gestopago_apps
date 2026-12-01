import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestopago_core/gestopago_core.dart';

class WebEditarClienteDialog extends StatefulWidget {
  final ClientePerfil perfil;
  final Future<bool> Function(ClienteActualizaRequest request) onGuardar;
  final String titulo;

  const WebEditarClienteDialog({
    super.key,
    required this.perfil,
    required this.onGuardar,
    this.titulo = 'Actualizar Información del Cliente',
  });

  @override
  State<WebEditarClienteDialog> createState() => _WebEditarClienteDialogState();
}

class _WebEditarClienteDialogState extends State<WebEditarClienteDialog> {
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
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740, maxHeight: 720),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFD6E0DA)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(22, 18, 16, 18),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border(bottom: BorderSide(color: AppColors.accent, width: 3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.manage_accounts_rounded, color: AppColors.accent, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.titulo,
                            style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w700),
                          ),
                          const Text(
                            'CURP, RFC y número de cuenta son inmutables por regla de negocio',
                            style: TextStyle(color: Color(0xFFD6E0DA), fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70),
                      onPressed: _guardando ? null : () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              // Form body
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Campos inmutables informativos
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Wrap(
                            spacing: 18,
                            runSpacing: 6,
                            children: [
                              _immutableChip('CURP', widget.perfil.curp ?? 'N/A'),
                              _immutableChip('RFC', widget.perfil.rfc ?? 'N/A'),
                              if (widget.perfil.cuentas.isNotEmpty)
                                _immutableChip('Cuenta', widget.perfil.cuentas.first.numeroCuenta),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        _sectionTitle('Datos Personales'),
                        const SizedBox(height: 12),
                        _twoCol(
                          TextFormField(
                            controller: _nombreCtrl,
                            decoration: const InputDecoration(labelText: 'Nombre *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Mínimo 2 caracteres' : null,
                          ),
                          TextFormField(
                            controller: _segundoNombreCtrl,
                            decoration: const InputDecoration(labelText: 'Segundo Nombre (opcional)'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _twoCol(
                          TextFormField(
                            controller: _paternoCtrl,
                            decoration: const InputDecoration(labelText: 'Apellido Paterno *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Mínimo 2 caracteres' : null,
                          ),
                          TextFormField(
                            controller: _maternoCtrl,
                            decoration: const InputDecoration(labelText: 'Apellido Materno *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Mínimo 2 caracteres' : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _twoCol(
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
                        ),
                        const SizedBox(height: 12),
                        _twoCol(
                          TextFormField(
                            controller: _nacionalidadCtrl,
                            decoration: const InputDecoration(labelText: 'Nacionalidad *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                          ),
                          DropdownButtonFormField<String>(
                            initialValue: _estadoCivil,
                            decoration: const InputDecoration(labelText: 'Estado Civil *'),
                            items: _estadosCiviles
                                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                                .toList(),
                            onChanged: (v) => setState(() => _estadoCivil = v ?? _estadosCiviles.first),
                          ),
                        ),
                        const SizedBox(height: 20),

                        _sectionTitle('Contacto e Información Laboral'),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Correo Electrónico *'),
                          validator: (v) => v == null || !v.contains('@') ? 'Correo inválido' : null,
                        ),
                        const SizedBox(height: 12),
                        _twoCol(
                          TextFormField(
                            controller: _telMovilCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 10,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(labelText: 'Teléfono Móvil (10 dígitos) *', counterText: ''),
                            validator: (v) => v == null || v.trim().length != 10 ? 'Exactamente 10 dígitos' : null,
                          ),
                          TextFormField(
                            controller: _telAltCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 10,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(labelText: 'Teléfono Alternativo (opcional)', counterText: ''),
                            validator: (v) => (v != null && v.trim().isNotEmpty && v.trim().length != 10)
                                ? 'Debe ser de 10 dígitos'
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _twoCol(
                          TextFormField(
                            controller: _ocupacionCtrl,
                            decoration: const InputDecoration(labelText: 'Ocupación *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                          ),
                          TextFormField(
                            controller: _empresaCtrl,
                            decoration: const InputDecoration(labelText: 'Empresa *'),
                            validator: (v) => v == null || v.trim().length < 4 ? 'Mínimo 4 caracteres' : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ingresoCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Ingreso Mensual (MXN) *', prefixText: '\$ '),
                          validator: (v) {
                            final n = double.tryParse(v?.trim() ?? '');
                            if (n == null || n <= 0) return 'Ingresa un monto mayor a 0';
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        _sectionTitle('Domicilio'),
                        const SizedBox(height: 12),
                        _twoCol(
                          TextFormField(
                            controller: _calleCtrl,
                            decoration: const InputDecoration(labelText: 'Calle *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _numExtCtrl,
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
                        ),
                        const SizedBox(height: 12),
                        _twoCol(
                          TextFormField(
                            controller: _coloniaCtrl,
                            decoration: const InputDecoration(labelText: 'Colonia *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                          ),
                          TextFormField(
                            controller: _cpCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 5,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(labelText: 'Código Postal (5 dígitos) *', counterText: ''),
                            validator: (v) => v == null || v.trim().length != 5 ? '5 dígitos' : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _twoCol(
                          TextFormField(
                            controller: _municipioCtrl,
                            decoration: const InputDecoration(labelText: 'Municipio / Alcaldía *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                          ),
                          TextFormField(
                            controller: _estadoCtrl,
                            decoration: const InputDecoration(labelText: 'Estado *'),
                            validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _paisCtrl,
                          decoration: const InputDecoration(labelText: 'País *'),
                          validator: (v) => v == null || v.trim().length < 2 ? 'Obligatorio' : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Footer actions
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _guardando ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _guardando ? null : _submit,
                      icon: _guardando
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_guardando ? 'Guardando...' : 'Guardar Cambios'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      ),
    );
  }

  Widget _immutableChip(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text('$label: ', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'monospace', color: AppColors.primary)),
      ],
    );
  }

  Widget _twoCol(Widget left, Widget right) {
    return LayoutBuilder(
      builder: (ctx, c) {
        if (c.maxWidth < 480) {
          return Column(
            children: [
              left,
              const SizedBox(height: 12),
              right,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: 12),
            Expanded(child: right),
          ],
        );
      },
    );
  }
}
