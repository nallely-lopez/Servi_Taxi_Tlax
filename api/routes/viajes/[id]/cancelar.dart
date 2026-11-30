import 'dart:io';

import 'package:api/consulta_viajes.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mysql_dart/mysql_dart.dart';

/// PATCH /viajes/[id]/cancelar.
/// Solo se puede cancelar un viaje aceptado: vuelve a pendiente y se le
/// quita el conductor para que otro lo pueda tomar.
Future<Response> onRequest(RequestContext context, String id) async {
  if (context.request.method != HttpMethod.patch) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final numero = int.tryParse(id);
  if (numero == null) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': 'El id del viaje debe ser un número'},
    );
  }
  final bd = context.read<MySQLConnectionPool>();
  return cambiarEstadoViaje(
    bd,
    numero,
    desde: 'aceptado',
    nuevo: 'pendiente',
    conductor: 'quitar',
  );
}
