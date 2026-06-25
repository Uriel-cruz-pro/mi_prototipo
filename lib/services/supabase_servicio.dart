import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/usuario.dart';
import 'historial_servicio.dart';

class SupabaseServicio {
  final SupabaseClient _cliente = Supabase.instance.client;

  /// LOGIN
  /// Resultado del login: {usuario, error}
  /// error puede ser: null (éxito), 'sin_internet', 'credenciales', 'error_general'
  Future<Map<String, dynamic>> iniciarSesion(String correo, String contrasena) async {
    try {
      final respuesta = await _cliente.auth.signInWithPassword(
        email: correo.trim(),
        password: contrasena.trim(),
      );
      final user = respuesta.user;
      if (user == null) return {'usuario': null, 'error': 'credenciales'};

      // Buscar perfil en tabla usuarios
      var perfil = await _cliente
          .from('usuarios')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      // Si no existe, crearlo automáticamente
      if (perfil == null) {
        await _cliente.from('usuarios').insert({
          'id': user.id,
          'nombre': user.email?.split('@')[0] ?? 'Usuario',
          'correo': user.email,
          'rol': 'empleado',
          'foto': null,
        });
        perfil = await _cliente
            .from('usuarios')
            .select()
            .eq('id', user.id)
            .maybeSingle();
      }

      // Historial login
      await HistorialServicio().guardarHistorial(user.id, user.email ?? '');

      final usuario = Usuario.fromMap(user.id, {
        'nombre': perfil?['nombre'] ?? 'Usuario',
        'correo': user.email,
        'rol': perfil?['rol'] ?? 'empleado',
        'foto': perfil?['foto'],
      });
      return {'usuario': usuario, 'error': null};
    } catch (e) {
      print("Error login: $e");
      final msg = e.toString().toLowerCase();
      if (msg.contains('socketexception') ||
          msg.contains('failed host lookup') ||
          msg.contains('no address associated') ||
          msg.contains('network') ||
          msg.contains('clientexception') ||
          msg.contains('retryablefetch')) {
        return {'usuario': null, 'error': 'sin_internet'};
      }
      if (msg.contains('invalid') || msg.contains('credentials') || msg.contains('password')) {
        return {'usuario': null, 'error': 'credenciales'};
      }
      return {'usuario': null, 'error': 'error_general'};
    }
  }

  /// LOGOUT
  Future<void> cerrarSesion() async {
    try {
      await _cliente.auth.signOut();
    } catch (e) {
      print("Error logout: $e");
    }
  }

  /// ACTUALIZAR PERFIL — nombre + foto (bucket perfiles, guardada con nombre de usuario)
  /// Retorna {ok: bool, fotoUrl: String?}
  Future<Map<String, dynamic>> actualizarPerfil({
    required String id,
    required String nombre,
    String? fotoPath,
  }) async {
    try {
      String? fotoUrl;

      // Si hay foto nueva, subirla al bucket "perfiles"
      if (fotoPath != null && fotoPath.isNotEmpty) {
        fotoUrl = await _subirFoto(id, nombre, fotoPath);
      }

      // Actualizar tabla usuarios
      final datos = <String, dynamic>{'nombre': nombre};
      if (fotoUrl != null) {
        datos['foto'] = fotoUrl;
      }

      await _cliente.from('usuarios').update(datos).eq('id', id);

      // También actualizar nombre en empleados si existe
      try {
        await _cliente.from('empleados').update({'nombre': nombre}).eq('id', id);
      } catch (_) {}

      print("Perfil actualizado en BD");
      return {'ok': true, 'fotoUrl': fotoUrl};
    } catch (e) {
      print("Error actualizar perfil: $e");
      return {'ok': false, 'fotoUrl': null};
    }
  }

  /// ACTUALIZAR CONTRASEÑA
  Future<bool> actualizarContrasena(String nuevaContrasena) async {
    try {
      await _cliente.auth.updateUser(
        UserAttributes(password: nuevaContrasena),
      );
      print("Contraseña actualizada");
      return true;
    } catch (e) {
      print("Error actualizar contraseña: $e");
      return false;
    }
  }

  /// SUBIR FOTO al bucket "perfiles" — guardada con nombre del usuario
  /// Borra la foto anterior antes de subir la nueva
  Future<String?> _subirFoto(String userId, String nombreUsuario, String filePath) async {
    try {
      final archivo = File(filePath);
      if (!await archivo.exists()) return null;

      // Nombre limpio del usuario para el archivo
      final nombreLimpio = nombreUsuario
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '_')
          .replaceAll(RegExp(r'_+'), '_');
      final extension = filePath.split('.').last;
      final ruta = '$nombreLimpio.$extension';

      // BORRAR foto anterior del usuario (todas las que coincidan)
      try {
        final archivos = await _cliente.storage.from('perfiles').list();
        final aEliminar = archivos
            .where((f) => f.name.startsWith(nombreLimpio))
            .map((f) => f.name)
            .toList();
        if (aEliminar.isNotEmpty) {
          await _cliente.storage.from('perfiles').remove(aEliminar);
          print("Foto anterior eliminada: $aEliminar");
        }
      } catch (_) {}

      // Subir nueva foto
      await _cliente.storage.from('perfiles').upload(
        ruta,
        archivo,
        fileOptions: const FileOptions(upsert: true),
      );

      // Obtener URL pública
      final url = _cliente.storage.from('perfiles').getPublicUrl(ruta);
      print("Foto subida a perfiles: $url");
      return url;
    } catch (e) {
      print("Error subir foto: $e");
      return null;
    }
  }

  /// CAMBIAR ROL (solo admin)
  Future<void> cambiarRol(String id, String nuevoRol) async {
    try {
      await _cliente.from('usuarios').update({'rol': nuevoRol}).eq('id', id);
    } catch (e) {
      print("Error cambiar rol: $e");
    }
  }
}