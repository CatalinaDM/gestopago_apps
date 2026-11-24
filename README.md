# Ecosistema Digital GestoPago (Flutter Web & Mobile)

Este repositorio contiene la solución completa para la **Unidad II: Desarrollo de un ecosistema de comercio digital mediante integración de servicios REST**, desarrollada **100% en Flutter y Dart** tanto para la aplicación Web como para la aplicación Móvil, conectada al backend de Spring Boot y a los servicios reales de GestoPago.

---

## 🏛️ Arquitectura del Proyecto

El ecosistema está estructurado como un monorepo modular con separación estricta de responsabilidades:

```text
gestopago_apps/
├── packages/
│   └── gestopago_core/          # Paquete compartido (Lógica de negocio, Red y Estado)
│       ├── lib/
│       │   ├── config/          # Constantes de API (detecta 10.0.2.2 en Android vs localhost:8081 en Web)
│       │   ├── models/          # Modelos de datos y DTOs tipados (Login, Catálogo, Pagos, Historial)
│       │   ├── network/         # Cliente Dio + AuthInterceptor (Manejo de Bearer Token y Revocación 401 AUTH-009)
│       │   ├── providers/       # Gestión de estado reactivo con Provider (AuthProvider, CatalogoProvider, PagoProvider)
│       │   ├── repositories/    # Capa de acceso a datos (AuthRepository, CatalogoRepository, PagoRepository)
│       │   ├── storage/         # Almacenamiento seguro (KeyStore/EncryptedSharedPreferences en Android, Fallback Web)
│       │   ├── theme/           # Identidad visual financiera unificada (Azul Marino #0A2540 y Turquesa #00D4B2)
│       │   └── utils/           # Formateadores de moneda (MXN) y fechas
│
├── gestopago_mobile/            # Aplicación Móvil nativa en Flutter (Android APK / AAB)
│   ├── android/                 # Configuración de paquete "com.gestopago.app" y permisos INTERNET
│   └── lib/
│       ├── screens/             # Vistas móviles: Login, 2FA, Home (BottomNav), Catálogo, Pago, Historial, Perfil
│       └── widgets/             # Diálogo de conflicto de sesión, Renderizador de Logos Base64 DataURI, Modales
│
└── gestopago_web/               # Aplicación Web nativa en Flutter Web
    └── lib/
        ├── screens/             # Vistas web: Login, 2FA, Dashboard con navegación lateral persistente, Catálogo Grid, Historial Table
        └── widgets/             # Diálogos modales centrados para pagos, comprobantes y conflicto de sesión
```

---

## 📋 Cumplimiento de la Rúbrica y Requisitos

| Requisito de la Rúbrica | Implementación |
| :--- | :--- |
| **Tecnología Exclusiva** | 100% Flutter y Dart en Web y Móvil (sin React, Angular, Vue o React Native). |
| **Preparación para Producción** | Móvil configurado con `applicationId "com.gestopago.app"` listo para APK/AAB. Web compilable con `flutter build web`. |
| **Control Centralizado de Sesión Única** | Un solo dispositivo activo a la vez. Si se inicia sesión en Web teniendo una activa en Móvil (o viceversa), se solicita confirmación de cierre forzado. Al completarse, la sesión anterior es revocada en tiempo real (`401 AUTH-009`). |
| **Doble Factor de Autenticación (2FA)** | Código OTP de 6 dígitos con expiración de 5 minutos cifrado en BCrypt en el backend. Incluye helper de auto-llenado para agilizar la evaluación docente. |
| **Consumo Real de GestoPago** | Transacciones reales vía `sendTx.do` (con cifrado AES-256 de parámetros). Cero datos simulados (*mock*). |
| **Cero `@PathVariable` (Seguridad)** | Todas las peticiones al backend se realizan mediante método `POST` con cuerpos JSON tipados (`{"datos": {...}}`), sin IDs expuestos en las rutas URL. |
| **Logotipos Oficiales** | Descarga e integración de logotipos oficiales PNG de GestoPago a través de proxy seguro en backend (`POST /catalogo/servicio-logo`) evitando bloqueos CORS en Web. |
| **Historial de Operaciones Exitosas** | Visualización exclusiva de compras con estado `EXITOSA` y modal detallado de comprobante con protección anti-IDOR. |
| **Identidad Visual Financiera** | Paleta profesional: Azul profundo (`#0A2540`), Turquesa (`#00D4B2`), Verde éxito (`#10B981`) y Rojo alerta (`#EF4444`). |

---

## 🚀 Guía de Ejecución

### Requisitos Previos
1. Tener el backend de Spring Boot corriendo en el puerto `8081` (`./gradlew bootRun`).
2. Flutter SDK versión 3.x instalado en el sistema.

### 1. Ejecutar Aplicación Web (Flutter Web)
```bash
cd gestopago_apps/gestopago_web
flutter run -d chrome
```

Para generar la compilación de producción para hosting:
```bash
flutter build web --release
```
*(Los archivos estáticos generados se ubicarán en `gestopago_web/build/web`)*.

---

### 2. Ejecutar Aplicación Móvil (Android)
Conecta tu dispositivo físico por USB (con depuración activada) o inicia un emulador de Android:
```bash
cd gestopago_apps/gestopago_mobile
flutter run
```

Para generar el paquete instalable APK o el paquete para Google Play Store (AAB):
```bash
# Para instalar directamente en un teléfono (APK):
flutter build apk --release

# Para subir a Google Play Console (AAB):
flutter build appbundle --release
```

---

## 🧪 Guion de Demostración para Evaluación Docente

Sigue estos pasos ordenados durante la presentación para validar el 100% de la funcionalidad solicitada:

1. **Paso 1: Inicio de Sesión Móvil**
   - Abre la app en el dispositivo móvil/emulador.
   - Ingresa:
     - **Correo:** `mariana.gomez@correo.com`
     - **Contraseña:** `Password123!`
   - Presiona **Iniciar Sesión**. La pantalla mostrará el campo de verificación 2FA.
   - Presiona el chip de auto-llenado con el código OTP demo generado y presiona **Verificar Código**.
   - Se abrirá la pantalla principal con el saldo actual de la cuenta, categorías y servicios con sus logotipos oficiales.

2. **Paso 2: Realización de un Pago Real de Servicio**
   - Selecciona el servicio **Telcel** o **Izzi Telecom**.
   - Selecciona el producto (ej. Recarga de saldo o Pago de mensualidad).
   - Ingresa los datos requeridos (ej. teléfono o referencia).
   - Presiona **Continuar al Pago**. Se abrirá el modal de confirmación con el resumen.
   - Ingresa el NIP (puedes usar el botón de auto-llenado del SoftToken seguro `6964`).
   - Confirma el pago. La transacción se enviará a GestoPago en tiempo real y mostrará el **Comprobante de Pago Exitoso** con folio y número de autorización.

3. **Paso 3: Verificación de Historial en Móvil**
   - En la barra inferior, presiona la pestaña **Historial**.
   - Comprueba que la compra recién realizada aparece listada con el importe, fecha y estado `EXITOSA`.
   - Toca la tarjeta para abrir el ticket digital detallado.

4. **Paso 4: Intento de Inicio de Sesión en la Web (Detección de Conflicto)**
   - Abre la aplicación en el navegador (`localhost`).
   - Ingresa las mismas credenciales (`mariana.gomez@correo.com` / `Password123!`) y presiona **Iniciar Sesión**.
   - **Resultado Inmediato:** El sistema detectará que existe una sesión activa y mostrará un diálogo modal:
     > *"Existe una sesión activa en la plataforma MOVIL. ¿Deseas finalizar la sesión anterior para ingresar aquí?"*

5. **Paso 5: Toma de Control de la Sesión en la Web**
   - En el diálogo, presiona **Finalizar sesión anterior y continuar**.
   - Ingresa el código 2FA emitido y confirma.
   - El navegador ingresará al **Dashboard Web de GestoPago**.

6. **Paso 6: Revocación Instantánea en la Aplicación Móvil**
   - Vuelve a la aplicación móvil e intenta realizar cualquier acción (ej. navegar de pestaña o refrescar el catálogo).
   - **Resultado Inmediato:** El interceptor de red capturará el error `401 (AUTH-009: Sesión revocada)`.
   - Se presentará una alerta bloqueante indicando:
     > *"Sesión Finalizada: Tu sesión ha sido finalizada porque se inició sesión en otro dispositivo (WEB)."*
   - Al aceptar, la app móvil devolverá al usuario a la pantalla de Login, limpiando las credenciales almacenadas de forma segura.

7. **Paso 7: Consistencia en la Web**
   - En el Dashboard Web, dirígete a la sección **Historial de Operaciones**.
   - Comprueba que las operaciones realizadas desde el móvil aparecen reflejadas con exactitud milimétrica.

