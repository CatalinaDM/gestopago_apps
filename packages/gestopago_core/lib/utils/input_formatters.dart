import 'package:flutter/services.dart';

/// Evita que el usuario inicie un campo con espacios en blanco
class NoLeadingSpaceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.startsWith(' ')) {
      final trimmed = newValue.text.trimLeft();
      return TextEditingValue(
        text: trimmed,
        selection: TextSelection.collapsed(offset: trimmed.length),
      );
    }
    return newValue;
  }
}

/// Convierte a mayúsculas automáticamente
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class AppInputFormatters {
  /// Solo letras con acentos, ñ y espacios (para nombres, apellidos, ocupación)
  static List<TextInputFormatter> get soloLetras => [
        NoLeadingSpaceFormatter(),
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s]')),
      ];

  /// Solo dígitos numéricos (para C.P., teléfono, etc.)
  static List<TextInputFormatter> get soloDigitos => [
        FilteringTextInputFormatter.digitsOnly,
      ];

  /// Solo números y letras sin espacios (para CURP, RFC)
  static List<TextInputFormatter> get alfanumericoMayusculas => [
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
        UpperCaseTextFormatter(),
      ];

  /// Alfanumérico con caracteres comunes de domicilio (calle, número ext/int)
  static List<TextInputFormatter> get domicilioTexto => [
        NoLeadingSpaceFormatter(),
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9áéíóúÁÉÍÓÚñÑüÜ#.,\-\s]')),
      ];

  /// Para correos electrónicos (sin espacios)
  static List<TextInputFormatter> get email => [
        FilteringTextInputFormatter.deny(RegExp(r'\s')),
      ];

  /// Para contraseñas (sin espacios)
  static List<TextInputFormatter> get password => [
        FilteringTextInputFormatter.deny(RegExp(r'\s')),
      ];

  /// Para montos monetarios o ingresos con decimales
  static List<TextInputFormatter> get monto => [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ];
}
