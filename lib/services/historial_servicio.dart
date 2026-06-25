import 'package:supabase_flutter/supabase_flutter.dart';

class HistorialServicio {
  final SupabaseClient _cliente = Supabase.instance.client;

  /// Guardar registro de login
  Future<void> guardarHistorial(String usuarioId, String correo) async {
    try {
      await _cliente.from('historial').insert({
        'usuario_id': usuarioId,
        'correo': correo,
        'accion': 'Inicio de sesión',
      }).select();

      print("HISTORIAL GUARDADO");
    } catch (e) {
      print("ERROR HISTORIAL: $e");
    }
  }

  /// Obtener todo el historial
  Future<List<Map<String, dynamic>>> obtenerHistorial() async {
    try {
      final respuesta = await _cliente
          .from('historial')
          .select()
          .order('fecha', ascending: false);

      return List<Map<String, dynamic>>.from(respuesta);
    } catch (e) {
      print("ERROR MOSTRAR HISTORIAL: $e");
      return [];
    }
  }

  /// Eliminar un registro de historial
  Future<void> eliminarHistorial(int id) async {
    try {
      await _cliente.from('historial').delete().eq('id', id);
      print("HISTORIAL ELIMINADO");
    } catch (e) {
      print("ERROR ELIMINAR HISTORIAL: $e");
    }
  }

  /// Borrar historiales de más de 7 días
  Future<void> eliminarHistorialViejo() async {
    try {
      final fechaLimite = DateTime.now().subtract(const Duration(days: 7));
      await _cliente
          .from('historial')
          .delete()
          .lt('fecha', fechaLimite.toIso8601String());

      print("HISTORIAL ANTIGUO LIMPIADO");
    } catch (e) {
      print("ERROR LIMPIAR HISTORIAL: $e");
    }
  }
}