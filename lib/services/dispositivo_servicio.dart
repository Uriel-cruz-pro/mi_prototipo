import 'package:supabase_flutter/supabase_flutter.dart';

class DispositivoServicio {
  final SupabaseClient cliente = Supabase.instance.client;

  /// Obtener dispositivos del usuario
  Future<List<Map<String, dynamic>>> obtenerDispositivos(
    String usuarioId,
  ) async {
    try {
      final respuesta = await cliente
          .from('dispositivos')
          .select()
          .eq('usuario_id', usuarioId)
          .order('creado_en', ascending: false);

      return List<Map<String, dynamic>>.from(respuesta);
    } catch (e) {
      print("ERROR OBTENER DISPOSITIVOS: $e");
      return [];
    }
  }

  /// Crear nuevo dispositivo
  Future<String?> crearDispositivo({
    required String usuarioId,
    required String nombre,
  }) async {
    try {
      final codigo = "UA-${DateTime.now().millisecondsSinceEpoch}";

      final respuesta = await cliente.from('dispositivos').insert({
        'usuario_id': usuarioId,
        'nombre': nombre,
        'codigo': codigo,
        'tipo': 'camara',
        'estado': 'desconectado',
      }).select().single();

      print("DISPOSITIVO CREADO");
      return respuesta['codigo'];
    } catch (e) {
      print("ERROR CREAR DISPOSITIVO: $e");
      return null;
    }
  }

  /// Buscar dispositivo por código
  Future<Map<String, dynamic>?> buscarCodigo(String codigo) async {
    try {
      final respuesta = await cliente
          .from('dispositivos')
          .select()
          .eq('codigo', codigo)
          .single();

      return respuesta;
    } catch (e) {
      print("DISPOSITIVO NO ENCONTRADO");
      return null;
    }
  }

  /// Conectar dispositivo
  Future<void> conectarDispositivo(String id) async {
    try {
      await cliente.from('dispositivos').update({
        'estado': 'conectado',
        'ultima_conexion': DateTime.now().toIso8601String(),
      }).eq('id', id);

      print("DISPOSITIVO CONECTADO");
    } catch (e) {
      print("ERROR CONECTAR: $e");
    }
  }

  /// Eliminar dispositivo
  Future<void> eliminarDispositivo(String id) async {
    try {
      await cliente.from('dispositivos').delete().eq('id', id);
    } catch (e) {
      print("ERROR ELIMINAR: $e");
    }
  }
}