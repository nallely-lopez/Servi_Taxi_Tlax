/// Datos públicos de un usuario: lo que la API le devuelve a la app.
///
/// Es el contrato entre la API y la app: las llaves de [toJson] son las
/// mismas del modelo Usuario de Flutter. NUNCA incluye la contraseña ni
/// su hash.
class UsuarioDto {
  /// Crea el DTO con todos sus campos.
  const UsuarioDto({
    required this.id,
    required this.nombreCompleto,
    required this.nombreCorto,
    required this.usuario,
    required this.correo,
    required this.rol,
    required this.calificacion,
  });

  /// Arma el DTO con una fila de la tabla usuarios (fila.assoc()).
  /// MySQL devuelve todo como texto; por eso se usa '${...}' y parse.
  factory UsuarioDto.desdeFila(Map<String, Object?> datos) {
    return UsuarioDto(
      id: int.parse('${datos['id']}'),
      nombreCompleto: '${datos['nombre_completo']}',
      nombreCorto: '${datos['nombre_corto']}',
      usuario: '${datos['usuario']}',
      correo: '${datos['correo']}',
      rol: '${datos['rol']}',
      calificacion: double.parse('${datos['calificacion']}'),
    );
  }

  /// Identificador del usuario.
  final int id;

  /// Nombre completo: "Lizeth Nallely López García".
  final String nombreCompleto;

  /// Nombre para el saludo: "Nallely".
  final String nombreCorto;

  /// Nombre de usuario sin @: "nallely".
  final String usuario;

  /// Correo electrónico.
  final String correo;

  /// "pasajero" o "conductor".
  final String rol;

  /// Promedio de estrellas (4.9).
  final double calificacion;

  /// Convierte el DTO en el JSON que recibe la app (llaves en camelCase).
  Map<String, Object> toJson() => {
        'id': id,
        'nombreCompleto': nombreCompleto,
        'nombreCorto': nombreCorto,
        'usuario': usuario,
        'correo': correo,
        'rol': rol,
        'calificacion': calificacion,
      };
}
