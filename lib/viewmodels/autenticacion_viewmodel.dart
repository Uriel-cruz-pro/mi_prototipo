import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/supabase_servicio.dart';

class AutenticacionViewModel extends ChangeNotifier {
  final SupabaseServicio _supabaseServicio = SupabaseServicio();

  Usuario? _usuario;
  bool _cargando = false;
  String? _errorLogin;

  Usuario? get usuario => _usuario;
  bool get cargando => _cargando;
  bool get autenticado => _usuario != null;
  String? get errorLogin => _errorLogin;

  Future<bool> iniciarSesion(
    String correo,
    String contrasena,
  ) async {
    _cargando = true;
    _errorLogin = null;
    notifyListeners();

    final resultado = await _supabaseServicio.iniciarSesion(
      correo,
      contrasena,
    );

    _cargando = false;

    if (resultado['error'] == null && resultado['usuario'] != null) {
      _usuario = resultado['usuario'] as Usuario;
      _errorLogin = null;
      notifyListeners();
      return true;
    }

    _usuario = null;
    _errorLogin = resultado['error'] as String?;
    notifyListeners();
    return false;
  }

  /// Actualizar el nombre del usuario en el estado local
  void actualizarNombre(String nuevoNombre) {
    if (_usuario != null) {
      _usuario = _usuario!.copyWith(nombre: nuevoNombre);
      notifyListeners();
    }
  }

  /// Actualizar la foto del usuario en el estado local
  void actualizarFoto(String? nuevaFoto) {
    if (_usuario != null) {
      _usuario = _usuario!.copyWith(foto: nuevaFoto);
      notifyListeners();
    }
  }

  Future<void> cerrarSesion() async {
    _cargando = true;
    notifyListeners();

    await _supabaseServicio.cerrarSesion();

    _usuario = null;
    _cargando = false;

    notifyListeners();
  }
}