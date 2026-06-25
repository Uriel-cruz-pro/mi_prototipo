import 'package:supabase_flutter/supabase_flutter.dart';

class AdministradorServicio {
  final SupabaseClient _cliente = Supabase.instance.client;

  /// Obtener todos los usuarios
  Future<List<Map<String, dynamic>>> obtenerUsuarios() async {
    try {
      final respuesta = await _cliente
          .from('usuarios')
          .select()
          .order('fecha_creacion', ascending: false);

      return List<Map<String, dynamic>>.from(respuesta);
    } catch (e) {
      print("ERROR USUARIOS: $e");
      return [];
    }
  }

  /// Crear usuario completo (auth + usuarios + empleados)
  /// IMPORTANTE: Guarda la sesión del admin antes de crear el usuario
  /// y la restaura después para que el admin no pierda su sesión
  Future<String?> crearUsuario({
    required String nombre,
    required String correo,
    required String password,
    required String rol,
  }) async {
    try {
      // 🔒 Guardar sesión actual del admin
      final sesionAdmin = _cliente.auth.currentSession;

      // 1️⃣ Crear cuenta para login
      final auth = await _cliente.auth.signUp(
        email: correo,
        password: password,
      );

      final id = auth.user?.id;
      if (id == null) {
        // Restaurar sesión del admin si falló
        if (sesionAdmin != null) {
          await _cliente.auth.setSession(sesionAdmin.refreshToken!);
        }
        return 'Error: No se pudo crear la cuenta';
      }

      // 2️⃣ Guardar en tabla usuarios
      await _cliente.from('usuarios').insert({
        'id': id,
        'nombre': nombre,
        'correo': correo,
        'rol': rol,
        'foto': null,
        'fecha_creacion': DateTime.now().toIso8601String(),
      });

      // 3️⃣ Guardar en tabla empleados
      try {
        await _cliente.from('empleados').insert({
          'id': id,
          'nombre': nombre,
          'correo': correo,
          'rol': rol,
          'fecha_creacion': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        // Si la tabla empleados no existe, no pasa nada
        print("Nota: tabla empleados no disponible: $e");
      }

      // 4️⃣ Crear perfil vacío
      try {
        await _cliente.from('perfiles').insert({
          'id': id,
          'telefono': '',
          'direccion': '',
          'puesto': '',
          'bio': '',
        });
      } catch (e) {
        print("Nota: tabla perfiles no disponible: $e");
      }

      // 🔓 Restaurar sesión del admin
      if (sesionAdmin != null) {
        await _cliente.auth.setSession(sesionAdmin.refreshToken!);
      }

      print("USUARIO CREADO CORRECTAMENTE: $nombre");
      return null; // null = sin error
    } catch (e) {
      print("ERROR CREAR USUARIO: $e");

      // Intentar restaurar sesión del admin en caso de error
      try {
        final sesion = _cliente.auth.currentSession;
        if (sesion != null) {
          await _cliente.auth.setSession(sesion.refreshToken!);
        }
      } catch (_) {}

      return 'Error: $e';
    }
  }

  /// Cambiar rol (en usuarios y empleados)
  Future<bool> cambiarRol(String id, String rol) async {
    try {
      await _cliente.from('usuarios').update({
        'rol': rol,
      }).eq('id', id);

      // También actualizar en empleados si existe
      try {
        await _cliente.from('empleados').update({
          'rol': rol,
        }).eq('id', id);
      } catch (_) {}

      return true;
    } catch (e) {
      print("ERROR CAMBIAR ROL: $e");
      return false;
    }
  }

  /// Eliminar usuario (de tablas, NO de auth porque requiere service_role)
  Future<bool> eliminarUsuario(String id) async {
    try {
      // Eliminar perfil
      try {
        await _cliente.from('perfiles').delete().eq('id', id);
      } catch (_) {}

      // Eliminar de empleados
      try {
        await _cliente.from('empleados').delete().eq('id', id);
      } catch (_) {}

      // Eliminar de usuarios
      await _cliente.from('usuarios').delete().eq('id', id);

      print("USUARIO ELIMINADO DE TABLAS: $id");
      return true;
    } catch (e) {
      print("ERROR ELIMINAR: $e");
      return false;
    }
  }

  /// Contar usuarios por rol
  Future<Map<String, int>> contarPorRol() async {
    try {
      final todos = await obtenerUsuarios();
      int admins = 0;
      int empleados = 0;

      for (final u in todos) {
        if (u['rol'] == 'admin') {
          admins++;
        } else {
          empleados++;
        }
      }

      return {
        'total': todos.length,
        'admins': admins,
        'empleados': empleados,
      };
    } catch (e) {
      return {'total': 0, 'admins': 0, 'empleados': 0};
    }
  }
}
