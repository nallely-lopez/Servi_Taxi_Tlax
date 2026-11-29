import 'dart:io';

import 'package:api/consulta_viajes.dart';
import 'package:api/convertir.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mysql_dart/mysql_dart.dart';

/// GET /viajes: lista viajes (filtros ?pasajeroId=, ?conductorId=, ?estado=).
/// POST /viajes: crea un viaje pendiente. El total se calcula aquí.
Future<Response> onRequest(RequestContext context) async {
  final bd = context.read<MySQLConnectionPool>();
  switch (context.request.method) {
    case HttpMethod.get:
      return _listar(context, bd);
    case HttpMethod.post:
      return _crear(context, bd);
    case HttpMethod.delete:
    case HttpMethod.head:
    case HttpMethod.options:
    case HttpMethod.patch:
    case HttpMethod.put:
      return Response(statusCode: HttpStatus.methodNotAllowed);
  }
}

Response _error(int codigo, String mensaje) =>
    Response.json(statusCode: codigo, body: {'error': mensaje});

Future<Response> _listar(RequestContext context, MySQLConnectionPool bd) async {
  final filtros = context.request.uri.queryParameters;

  int? entero(String nombre) => int.tryParse(filtros[nombre] ?? '');
  for (final nombre in ['pasajeroId', 'conductorId']) {
    if (filtros.containsKey(nombre) && entero(nombre) == null) {
      return _error(HttpStatus.badRequest, '$nombre debe ser un número');
    }
  }
  final estado = filtros['estado'];
  if (estado != null && !estadosValidos.contains(estado)) {
    return _error(
      HttpStatus.badRequest,
      'estado debe ser: ${estadosValidos.join(', ')}',
    );
  }

  final viajes = await consultarViajes(
    bd,
    pasajeroId: entero('pasajeroId'),
    conductorId: entero('conductorId'),
    estado: estado,
  );
  return Response.json(body: viajes);
}

Future<Response> _crear(RequestContext context, MySQLConnectionPool bd) async {
  final Map<String, dynamic> datos;
  try {
    datos = await context.request.json() as Map<String, dynamic>;
  } on Object {
    return _error(HttpStatus.badRequest, 'El cuerpo debe ser un JSON válido');
  }

  final pasajeroId = datos['pasajeroId'];
  final servicioId = datos['servicioId'];
  final origenId = datos['origenId'];
  final destinoId = datos['destinoId'];
  if (pasajeroId is! int ||
      servicioId is! int ||
      origenId is! int ||
      destinoId is! int) {
    return _error(
      HttpStatus.badRequest,
      'Faltan pasajeroId, servicioId, origenId o destinoId (números)',
    );
  }
  if (origenId == destinoId) {
    return _error(
      HttpStatus.unprocessableEntity,
      'El origen y el destino deben ser distintos',
    );
  }

  final pasajero = await bd.execute(
    'SELECT id FROM usuarios WHERE id = :id',
    {'id': pasajeroId},
  );
  if (pasajero.rows.isEmpty) {
    return _error(HttpStatus.notFound, 'Pasajero no encontrado');
  }

  final servicio = await bd.execute(
    'SELECT tarifa_base, precio_km FROM servicios WHERE id = :id',
    {'id': servicioId},
  );
  if (servicio.rows.isEmpty) {
    return _error(HttpStatus.notFound, 'Servicio no encontrado');
  }

  final ruta = await bd.execute(
    'SELECT km, minutos FROM rutas '
    'WHERE origen_id = :origen AND destino_id = :destino LIMIT 1',
    {'origen': origenId, 'destino': destinoId},
  );
  if (ruta.rows.isEmpty) {
    return _error(
      HttpStatus.unprocessableEntity,
      'No hay una ruta registrada entre esos lugares',
    );
  }

  final tarifa = servicio.rows.first.assoc();
  final trayecto = ruta.rows.first.assoc();
  final km = aDecimal(trayecto['km']);
  final minutos = aEntero(trayecto['minutos']);
  // Tarifa base + km × precio por km, redondeado a centavos.
  final total = ((aDecimal(tarifa['tarifa_base']) +
              km * aDecimal(tarifa['precio_km'])) *
          100)
      .round() /
      100;

  // El folio necesita el id; se guarda uno temporal y luego se corrige.
  final insercion = await bd.execute(
    'INSERT INTO viajes (folio, pasajero_id, servicio_id, origen_id, '
    'destino_id, km, minutos, total, estado, fecha_hora) VALUES '
    "(:folio, :pasajero, :servicio, :origen, :destino, :km, :minutos, "
    ":total, 'pendiente', NOW())",
    {
      'folio': 'TMP-${DateTime.now().microsecondsSinceEpoch}',
      'pasajero': pasajeroId,
      'servicio': servicioId,
      'origen': origenId,
      'destino': destinoId,
      'km': km,
      'minutos': minutos,
      'total': total,
    },
  );
  final nuevoId = insercion.lastInsertID.toInt();
  await bd.execute(
    'UPDATE viajes SET folio = :folio WHERE id = :id',
    {'folio': 'VT-$nuevoId', 'id': nuevoId},
  );

  final creado = await consultarViajes(bd, id: nuevoId);
  return Response.json(statusCode: HttpStatus.created, body: creado.first);
}
