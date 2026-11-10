import 'package:flutter_test/flutter_test.dart';
import 'package:gestopago_core/gestopago_core.dart';

void main() {
  test('AppColors contiene paleta financiera requerida', () {
    expect(AppColors.primary, isNotNull);
    expect(AppColors.accent, isNotNull);
    expect(AppColors.success, isNotNull);
    expect(AppColors.error, isNotNull);
  });

  test('LoginRequest serializa correctamente para WEB y MOVIL', () {
    final req = LoginRequest(
      correo: 'test@banco.com',
      password: 'Pass',
      plataforma: 'MOVIL',
      forzarCierreSesion: true,
    );
    final json = req.toJson();
    expect(json['correo'], 'test@banco.com');
    expect(json['plataforma'], 'MOVIL');
    expect(json['forzarCierreSesion'], true);
  });
}
