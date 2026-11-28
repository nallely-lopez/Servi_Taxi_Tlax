import 'dart:io';

import 'package:api/consulta_usuarios.dart';
import 'package:api/dto/usuario_dto.dart';
import 'package:api/peticion.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mysql_dart/mysql_dart.dart';

/// POST /auth/login: inicia sesión con usuario y contraseña.
///
/// Cuerpo: {"usuario": "nallely", "contrasena": "demo123"}
/// 200 con el usuario · 400 si falta un dato · 401 si no coinciden.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final cuerpo = await leerCuerpo(context);
  if (cuerpo == null) {
    return errorJson(HttpStatus.badRequest, 'El cuerpo debe ser JSON');
  }
  final usuario = limpiarUsuario(texto(cuerpo['usuario']));
  final contrasena = texto(cuerpo['contrasena']);
  if (usuario.isEmpty || contrasena.isEmpty) {
    return errorJson(
      HttpStatus.badRequest,
      'Escribe tu usuario y tu contraseña',
    );
  }

  // MySQL calcula el SHA-256 de lo que escribió el usuario y lo compara
  // con el guardado. La contraseña original nunca se guarda.
  final bd = context.read<MySQLConnectionPool>();
  final resultado = await bd.execute(
    'SELECT $columnasUsuario FROM usuarios '
    'WHERE usuario = :usuario AND contrasena_hash = SHA2(:contrasena, 256)',
    {'usuario': usuario, 'contrasena': contrasena},
  );
  if (resultado.rows.isEmpty) {
    return errorJson(
      HttpStatus.unauthorized,
      'Usuario o contraseña incorrectos',
    );
  }
  final encontrado = UsuarioDto.desdeFila(resultado.rows.first.assoc());
  return Response.json(body: encontrado.toJson());
}
