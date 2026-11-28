/// Dirección de la API de ServiTlax (solo local, decisión del docente).
///
/// El emulador de Android tiene su propio "localhost": para llegar a la
/// computadora donde corre `dart_frog dev` usa la dirección especial
/// 10.0.2.2.
class ApiConfig {
  ApiConfig._();

  static const urlBase = 'http://10.0.2.2:8080';

  /// Si la API no responde en este tiempo, se muestra un error.
  static const tiempoLimite = Duration(seconds: 8);
}
