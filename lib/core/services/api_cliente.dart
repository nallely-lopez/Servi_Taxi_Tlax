import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_config.dart';

/// Error que devolvió la API: el código HTTP y el mensaje de
/// {"error": "..."}. El estado 0 significa que no hubo conexión.
class ApiException implements Exception {
  final int estado;
  final String mensaje;

  const ApiException(this.estado, this.mensaje);

  @override
  String toString() => mensaje;
}

/// Hace las peticiones HTTP a la API y convierte las respuestas JSON.
/// Lo usan los services; las pantallas nunca lo llaman directamente.
class ApiCliente {
  ApiCliente._();

  static const _encabezados = {'Content-Type': 'application/json'};

  /// GET: pedir datos. Ejemplo: ApiCliente.get('/servicios').
  static Future<dynamic> get(String ruta) {
    return _enviar(() => http.get(_url(ruta)));
  }

  /// POST: enviar datos nuevos. Ejemplo: login, registro, crear viaje.
  static Future<dynamic> post(String ruta, Map<String, Object?> cuerpo) {
    return _enviar(() => http.post(
          _url(ruta),
          headers: _encabezados,
          body: jsonEncode(cuerpo),
        ));
  }

  /// PATCH: cambiar algo que ya existe. Ejemplo: aceptar un viaje.
  static Future<dynamic> patch(String ruta, [Map<String, Object?>? cuerpo]) {
    return _enviar(() => http.patch(
          _url(ruta),
          headers: _encabezados,
          body: jsonEncode(cuerpo ?? {}),
        ));
  }

  static Uri _url(String ruta) => Uri.parse('${ApiConfig.urlBase}$ruta');

  /// Envía la petición, espera la respuesta y la revisa.
  static Future<dynamic> _enviar(
    Future<http.Response> Function() peticion,
  ) async {
    final http.Response respuesta;
    try {
      respuesta = await peticion().timeout(ApiConfig.tiempoLimite);
    } on Exception {
      // Sin red, API apagada o tardó demasiado.
      throw const ApiException(
        0,
        'No se pudo conectar con el servidor. ¿Está corriendo la API?',
      );
    }

    // utf8.decode para que los acentos (López, Sánchez) se lean bien.
    final texto = utf8.decode(respuesta.bodyBytes);
    final datos = texto.isEmpty ? null : jsonDecode(texto);

    // 200 a 299 = todo bien.
    if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
      return datos;
    }
    final mensaje = (datos is Map && datos['error'] is String)
        ? datos['error'] as String
        : 'Error ${respuesta.statusCode} del servidor';
    throw ApiException(respuesta.statusCode, mensaje);
  }
}
