import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../viewmodels/autenticacion_viewmodel.dart';
import '../services/supabase_servicio.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/particulas_fondo.dart';

class PerfilView extends StatefulWidget {
  const PerfilView({super.key});
  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  final nombreCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final servicio = SupabaseServicio();
  File? imagen;
  bool _initialized = false;
  bool _guardando = false;
  bool _ocultar = true;

  @override
  void dispose() {
    nombreCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> seleccionarImagen() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
        source: ImageSource.gallery, maxWidth: 800, imageQuality: 80);
    if (img != null) setState(() => imagen = File(img.path));
  }

  Future<void> guardar() async {
    if (nombreCtrl.text.trim().isEmpty) {
      _snack("El nombre no puede estar vacío", false);
      return;
    }
    setState(() => _guardando = true);
    final auth = Provider.of<AutenticacionViewModel>(context, listen: false);
    final userId = auth.usuario!.id;

    final resultado = await servicio.actualizarPerfil(
        id: userId, nombre: nombreCtrl.text.trim(), fotoPath: imagen?.path);

    final ok = resultado['ok'] as bool;
    final fotoUrl = resultado['fotoUrl'] as String?;

    if (passwordCtrl.text.trim().isNotEmpty) {
      if (passwordCtrl.text.trim().length < 6) {
        _snack("La contraseña debe tener al menos 6 caracteres", false);
        setState(() => _guardando = false);
        return;
      }
      final passOk =
          await servicio.actualizarContrasena(passwordCtrl.text.trim());
      if (!passOk) {
        _snack("Error al actualizar contraseña", false);
        setState(() => _guardando = false);
        return;
      }
      passwordCtrl.clear();
    }

    if (ok) {
      auth.actualizarNombre(nombreCtrl.text.trim());
      // Actualizar la foto en el estado global (drawer, appbar, etc.)
      if (fotoUrl != null) {
        auth.actualizarFoto(fotoUrl);
      }
    }
    setState(() => _guardando = false);
    _snack(ok ? "Perfil guardado correctamente" : "Error al guardar", ok);
  }

  void _snack(String msg, bool ok) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
      Icon(ok ? Icons.check_circle : Icons.error_outline,
          color: ok ? const Color(0xFF22C55E) : const Color(0xFFEF4444)),
      const SizedBox(width: 12),
      Expanded(child: Text(msg)),
    ])));
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AutenticacionViewModel>(context);
    final user = auth.usuario;
    if (!_initialized && user != null) {
      nombreCtrl.text = user.nombre;
      _initialized = true;
    }
    final esAdmin = user?.rol == "admin";

    return Stack(children: [
      const ParticulasFondo(),
      SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(children: [
              const Text("Mi Perfil",
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: esAdmin
                            ? const Color(0xFFFBBF24).withOpacity(0.1)
                            : const Color(0xFF22C55E).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: esAdmin
                                ? const Color(0xFFFBBF24).withOpacity(0.15)
                                : const Color(0xFF22C55E).withOpacity(0.15))),
                    child: Text(esAdmin ? "👑 Admin" : "👤 Empleado",
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: esAdmin
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFF22C55E))),
                  ),
                ),
              ),
            ]),
          ),

          // Avatar
          GestureDetector(
            onTap: seleccionarImagen,
            child: Stack(children: [
              Container(
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFF22C55E).withOpacity(0.3),
                        width: 3)),
                child: CircleAvatar(
                    radius: 55,
                    backgroundColor: const Color(0xFF1A2332),
                    backgroundImage: _obtenerImagen(user),
                    child: _sinImagen(user)
                        ? Text(
                            user?.nombre.isNotEmpty == true
                                ? user!.nombre[0].toUpperCase()
                                : "U",
                            style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF22C55E)))
                        : null),
              ),
              Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: const Color(0xFF22C55E),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFF0B1120), width: 3)),
                      child: const Icon(Icons.camera_alt_rounded,
                          color: Colors.white, size: 16))),
            ]),
          ),
          const SizedBox(height: 8),
          Text(user?.nombre ?? '',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 2),
          Text(user?.correo ?? '',
              style: TextStyle(
                  fontSize: 14, color: Colors.white.withOpacity(0.4))),

          const SizedBox(height: 24),

          // Info banner
          LiquidGlassCard(
            borderColor: const Color(0xFF22C55E).withOpacity(0.15),
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded,
                  color: Color(0xFF22C55E), size: 20),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(
                      "Puedes editar tu nombre, contraseña y foto de perfil",
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.6)))),
            ]),
          ),

          const SizedBox(height: 20),

          // Nombre
          _seccion("Nombre"),
          const SizedBox(height: 8),
          LiquidGlassInput(
              controller: nombreCtrl,
              label: "Nombre completo",
              icon: Icons.person_outline_rounded),

          const SizedBox(height: 20),

          // Correo (no editable)
          _seccion("Correo electrónico"),
          const SizedBox(height: 8),
          LiquidGlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            borderColor: Colors.white.withOpacity(0.04),
            child: Row(children: [
              Icon(Icons.email_outlined,
                  color: Colors.white.withOpacity(0.2), size: 20),
              const SizedBox(width: 12),
              Text(user?.correo ?? '',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.35), fontSize: 15)),
              const Spacer(),
              Icon(Icons.lock_rounded,
                  color: Colors.white.withOpacity(0.15), size: 16),
            ]),
          ),

          const SizedBox(height: 20),

          // Contraseña
          _seccion("Nueva contraseña (opcional)"),
          const SizedBox(height: 8),
          LiquidGlassInput(
            controller: passwordCtrl,
            label: "Escribe nueva contraseña",
            icon: Icons.lock_outline_rounded,
            obscure: _ocultar,
            suffixIcon: IconButton(
                icon: Icon(
                    _ocultar
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white.withOpacity(0.3),
                    size: 20),
                onPressed: () => setState(() => _ocultar = !_ocultar)),
          ),

          const SizedBox(height: 32),

          // Botón guardar
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _guardando ? null : guardar,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      disabledBackgroundColor:
                          const Color(0xFF22C55E).withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0),
                  child: _guardando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                              Icon(Icons.save_rounded, size: 20),
                              SizedBox(width: 8),
                              Text("Guardar cambios",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                            ]),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          Text("La foto se guarda en el bucket 'perfiles' con tu nombre",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 11, color: Colors.white.withOpacity(0.2))),
        ]),
      ),
    ]);
  }

  ImageProvider? _obtenerImagen(dynamic user) {
    if (imagen != null) return FileImage(imagen!);
    if (user?.foto != null && user!.foto!.isNotEmpty) {
      return NetworkImage(user.foto!);
    }
    return null;
  }

  bool _sinImagen(dynamic user) {
    return imagen == null &&
        (user?.foto == null || user?.foto?.isEmpty == true);
  }

  Widget _seccion(String titulo) {
    return Align(
        alignment: Alignment.centerLeft,
        child: Text(titulo,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.35),
                letterSpacing: 0.3)));
  }
}