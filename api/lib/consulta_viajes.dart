import 'dart:io';

import 'package:api/convertir.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mysql_dart/mysql_dart.dart';

/// Estados que puede tener un viaje (los mismos que el ENUM de la base).
const estadosValidos = ['pendiente', 'aceptado', 'completado'];

const _consultaViajes = '''
SELECT v.id, v.pasajero_id, p.nombre_completo AS pasajero_nombre,
       v.conductor_id, c.nombre_completo AS conductor_nombre,
       v.servicio_id, s.nombre AS servicio_nombre,
       lo.nombre AS origen, ld.nombre AS destino,
       v.km, v.minutos, v.total, v.estado, v.fecha_hora
FROM viajes v
JOIN usuarios p ON p.id = v.pasajero_id
LEFT JOIN usuarios c ON c.id = v.conductor_id
JOIN servicios s ON s.id = v.servicio_id
JOIN lugares lo ON lo.id = v.origen_id
JOIN lugares ld ON ld.id = v.destino_id
''';

/// Lee viajes con el mismo formato que assets/data/viajes.json de la app.
/// Los filtros son opcionales y se pueden combinar.
Future<List<Map<String, Object?>>> consultarViajes(
  MySQLConnectionPool bd, {
  int? id,
  int? pasajeroId,
  int? conductorId,
  String? estado,
}) async {
  final condiciones = <String>[];
  final parametros = <String, dynamic>{};
  if (id != null) {
    condiciones.add('v.id = :id');
    parametros['id'] = id;
  }
  if (pasajeroId != null) {
    condiciones.add('v.pasajero_id = :pasajeroId');
    parametros['pasajeroId'] = pasajeroId;
  }
  if (conductorId != null) {
    condiciones.add('v.conductor_id = :conductorId');
    parametros['conductorId'] = conductorId;
  }
  if (estado != null) {
    condiciones.add('v.estado = :estado');
    parametros['estado'] = estado;
  }
  final donde =
      condiciones.isEmpty ? '' : 'WHERE ${condiciones.join(' AND ')}';
  final resultado = await bd.execute(
    '$_consultaViajes $donde ORDER BY v.fecha_hora DESC, v.id DESC',
    parametros.isEmpty ? null : parametros,
  );
  return [for (final fila in resultado.rows) _viajeAJson(fila.assoc())];
}

Map<String, Object?> _viajeAJson(Map<String, dynamic> datos) {
  final conductorId = datos['conductor_id'];
  return <String, Object?>{
    'id': aEntero(datos['id']),
    'pasajeroId': aEntero(datos['pasajero_id']),
    'pasajeroNombre': datos['pasajero_nombre'],
    'conductorId': conductorId == null ? null : aEntero(conductorId),
    'conductorNombre': datos['conductor_nombre'],
    'servicioId': aEntero(datos['servicio_id']),
    'servicioNombre': datos['servicio_nombre'],
    'origen': datos['origen'],
    'destino': datos['destino'],
    'distanciaKm': aDecimal(datos['km']),
    'minutos': aEntero(datos['minutos']),
    'total': aDecimal(datos['total']),
    'estado': datos['estado'],
    // MySQL devuelve "2026-11-22 09:20:00";
    // la app espera "2026-11-22T09:20:00".
    'fecha': (datos['fecha_hora'] as String? ?? '').replaceFirst(' ', 'T'),
  };
}

/// Cambia el estado de un viaje solo si hoy está en [desde].
/// Si no existe responde 404; si está en otro estado responde 409.
/// [conductor]: 'asignar' guarda [conductorId], 'quitar' lo deja vacío y
/// null no lo toca.
Future<Response> cambiarEstadoViaje(
  MySQLConnectionPool bd,
  int id, {
  required String desde,
  required String nuevo,
  String? conductor,
  int? conductorId,
}) async {
  final existentes = await consultarViajes(bd, id: id);
  if (existentes.isEmpty) {
    return Response.json(
      statusCode: HttpStatus.notFound,
      body: {'error': 'Viaje no encontrado'},
    );
  }

  final cambios = StringBuffer('estado = :nuevo');
  final parametros = <String, dynamic>{
    'nuevo': nuevo,
    'id': id,
    'desde': desde,
  };
  if (conductor == 'asignar') {
    cambios.write(', conductor_id = :conductorId');
    parametros['conductorId'] = conductorId;
  } else if (conductor == 'quitar') {
    cambios.write(', conductor_id = NULL');
  }

  // El estado se revisa dentro del mismo UPDATE: si dos conductores aceptan
  // a la vez, solo uno lo logra.
  final resultado = await bd.execute(
    'UPDATE viajes SET $cambios WHERE id = :id AND estado = :desde',
    parametros,
  );
  if (resultado.affectedRows.toInt() == 0) {
    final actual = existentes.first['estado'];
    return Response.json(
      statusCode: HttpStatus.conflict,
      body: {
        'error': 'El viaje está $actual y no se puede pasar a $nuevo',
      },
    );
  }

  final actualizado = await consultarViajes(bd, id: id);
  return Response.json(body: actualizado.first);
}
