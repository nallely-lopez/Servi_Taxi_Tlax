import 'dart:io';

import 'package:api/consulta_viajes.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mysql_dart/mysql_dart.dart';

/// PATCH /viajes/[id]/aceptar con {"conductorId": 2}.
/// Solo se puede aceptar un viaje pendiente; guarda el conductor.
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

  final Map<String, dynamic> datos;
  try {
    datos = await context.request.json() as Map<String, dynamic>;
  } on Object {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': 'El cuerpo debe ser un JSON válido'},
    );
  }
  final conductorId = datos['conductorId'];
  if (conductorId is! int) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': 'Falta conductorId (número)'},
    );
  }

  final bd = context.read<MySQLConnectionPool>();
  final conductor = await bd.execute(
    "SELECT id FROM usuarios WHERE id = :id AND rol = 'conductor'",
    {'id': conductorId},
  );
  if (conductor.rows.isEmpty) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'error': 'El conductorId no corresponde a un conductor'},
    );
  }

  return cambiarEstadoViaje(
    bd,
    numero,
    desde: 'pendiente',
    nuevo: 'aceptado',
    conductor: 'asignar',
    conductorId: conductorId,
  );
}
