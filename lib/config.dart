/// Configuración general de la app.
///
/// Para cambiar la matrícula: edita [AppConfig.matricula], el `android:label`
/// en `android/app/src/main/AndroidManifest.xml` y regenera el ícono
/// (ver README, sección "Ícono").
class AppConfig {
  AppConfig._();

  static const String appName = 'cielo_obs';
  static const String matricula = '20231415';
  static const String appLabel = '${appName}_$matricula';
  static const String version = '1.0.0';

  /// Duración máxima de una nota de voz.
  static const Duration maxAudio = Duration(minutes: 5);

  static const String fraseDefault =
      'Mirar el cielo con curiosidad es el primer paso de toda ciencia: '
      'cada observación cuenta.';
}
