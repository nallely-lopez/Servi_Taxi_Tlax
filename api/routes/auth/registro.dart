import 'dart:io';

import 'package:api/consulta_usuarios.dart';
import 'package:api/peticion.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mysql_dart/mysql_dart.dart';

/// POST /auth/registro: crea una cuenta de pasajero o conductor.
///
/// Cuerpo: {"nombreCompleto": "...", "usuario": "...", "correo": "...",
///          "contrasena": "...", "esConductor": false}
/// 201 con el usuario · 400 datos inválidos · 409 usuario/correo repetido.
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }
  final cuerpo = await leerCuerpo(context);
  if (cuerpo == null) {
    return errorJson(HttpStatus.badRequest, 'El cuerpo debe ser JSON');
  }
  final nombre = texto(cuerpo['nombreCompleto']).trim();
  final usuario = limpiarUsuario(texto(cuerpo['usuario']));
  final correo = texto(cuerpo['correo']).trim().toLowerCase();
  final contrasena = texto(cuerpo['contrasena']);
  final esConductor = cuerpo['esConductor'] == true;

  // Mismas reglas que la pantalla de Registro de la app.
  // La API valida otra vez porque cualquiera puede llamarla sin la app.
  final error = nombre.length < 3
      ? 'El nombre debe tener al menos 3 letras'
      : usuario.length < 3
          ? 'El usuario debe tener al menos 3 caracteres'
          : (!correo.contains('@') || !correo.contains('.'))
              ? 'El correo no es válido'
              : contrasena.length < 8
                  ? 'La contraseña debe tener al menos 8 caracteres'
                  : null;
  if (error != null) return errorJson(HttpStatus.badRequest, error);

  final bd = context.read<MySQLConnectionPool>();
  final repetido = await bd.execute(
    'SELECT id FROM usuarios WHERE usuario = :usuario OR correo = :correo',
    {'usuario': usuario, 'correo': correo},
  );
  if (repetido.rows.isNotEmpty) {
    return errorJson(
      HttpStatus.conflict,
      'Ese usuario o correo ya está registrado',
    );
  }

  final insertado = await bd.execute(
    'INSERT INTO usuarios (nombre_completo, nombre_corto, usuario, correo, '
    'contrasena_hash, rol) VALUES (:nombre, :corto, :usuario, :correo, '
    'SHA2(:contrasena, 256), :rol)',
    {
      'nombre': nombre,
      'corto': nombre.split(RegExp(r'\s+')).first,
      'usuario': usuario,
      'correo': correo,
      'contrasena': contrasena,
      'rol': esConductor ? 'conductor' : 'pasajero',
    },
  );

  // lastInsertID: el id que MySQL le dio al usuario nuevo (AUTO_INCREMENT).
  final nuevo = await buscarUsuarioPorId(bd, insertado.lastInsertID.toInt());
  if (nuevo == null) {
    return errorJson(
      HttpStatus.internalServerError,
      'No se pudo leer el usuario creado',
    );
  }
  return Response.json(statusCode: HttpStatus.created, body: nuevo.toJson());
}
