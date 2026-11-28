import 'package:dart_frog/dart_frog.dart';

/// Lee el cuerpo JSON de la petición.
/// Devuelve null si no viene o no es un objeto JSON ({...}).
Future<Map<String, dynamic>?> leerCuerpo(RequestContext context) async {
  try {
    final cuerpo = await context.request.json();
    return cuerpo is Map<String, dynamic> ? cuerpo : null;
  } on FormatException {
    return null;
  }
}

/// Devuelve el valor como texto, o '' si no es texto (o no viene).
String texto(Object? valor) => valor is String ? valor : '';

/// Respuesta de error con el mismo formato en toda la API:
/// {"error": "mensaje"}.
Response errorJson(int estado, String mensaje) {
  return Response.json(statusCode: estado, body: {'error': mensaje});
}
