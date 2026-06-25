class Usuario {
  final String id;
  final String nombre;
  final String correo;
  final String rol; // 👑 admin | empleado
  final String? foto; // 🖼️ foto de perfil (opcional)

  Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    this.foto,
  });

  // 🔥 convertir desde Supabase (Map)
  factory Usuario.fromMap(String id, Map<String, dynamic> data) {
    return Usuario(
      id: id,
      nombre: data['nombre'] ?? '',
      correo: data['correo'] ?? '',
      rol: data['rol'] ?? 'empleado',
      foto: data['foto'],
    );
  }

  // 🔥 convertir a Map (para guardar en Supabase)
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'correo': correo,
      'rol': rol,
      'foto': foto,
    };
  }

  // 🔐 copiar con cambios (útil para editar perfil)
  Usuario copyWith({
    String? nombre,
    String? correo,
    String? rol,
    String? foto,
  }) {
    return Usuario(
      id: id,
      nombre: nombre ?? this.nombre,
      correo: correo ?? this.correo,
      rol: rol ?? this.rol,
      foto: foto ?? this.foto,
    );
  }
}