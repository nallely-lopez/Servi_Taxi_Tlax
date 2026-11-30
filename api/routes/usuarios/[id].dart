import 'dart:io';

import 'package:api/consulta_usuarios.dart';
import 'package:api/peticion.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mysql_dart/mysql_dart.dart';

/// GET /usuarios/[id]: datos públicos de un usuario.
Future<Response> onRequest(RequestContext context, String id) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final numero = int.tryParse(id);
  if (numero == null) {
    return errorJson(
      HttpStatus.badRequest,
      'El id del usuario debe ser un número',
    );
  }
  final bd = context.read<MySQLConnectionPool>();
  final usuario = await buscarUsuarioPorId(bd, numero);
  if (usuario == null) {
    return errorJson(HttpStatus.notFound, 'Usuario no encontrado');
  }
  return Response.json(body: usuario.toJson());
}
