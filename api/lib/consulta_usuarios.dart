import 'package:api/dto/usuario_dto.dart';
import 'package:mysql_dart/mysql_dart.dart';

/// Columnas públicas de la tabla usuarios. contrasena_hash NO está:
/// así es imposible devolverla por error.
const columnasUsuario = 'id, nombre_completo, nombre_corto, usuario, '
    'correo, rol, calificacion';

/// Limpia el nombre de usuario igual que la app: sin espacios, sin @
/// y en minúsculas ("@Nallely " → "nallely").
String limpiarUsuario(String usuario) {
  return usuario.trim().replaceFirst('@', '').toLowerCase();
}

/// Busca un usuario por su id. Devuelve null si no existe.
Future<UsuarioDto?> buscarUsuarioPorId(
  MySQLConnectionPool bd,
  int id,
) async {
  final resultado = await bd.execute(
    'SELECT $columnasUsuario FROM usuarios WHERE id = :id',
    {'id': id},
  );
  if (resultado.rows.isEmpty) return null;
  return UsuarioDto.desdeFila(resultado.rows.first.assoc());
}
