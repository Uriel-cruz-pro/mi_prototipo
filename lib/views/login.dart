import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../viewmodels/autenticacion_viewmodel.dart';
import '../widgets/particulas_fondo.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> with SingleTickerProviderStateMixin {
  final correoController = TextEditingController();
  final contrasenaController = TextEditingController();
  bool ocultar = true;
  bool recordar = false;

  late AnimationController controller;
  late Animation<double> fade;
  late Animation<Offset> slide;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
    );
    slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
    );
    controller.forward();

    // Cargar credenciales guardadas
    _cargarCredenciales();
  }

  /// Cargar correo y contraseña guardadas en SharedPreferences
  Future<void> _cargarCredenciales() async {
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getBool('recordar') ?? false;
    if (guardado) {
      final correo = prefs.getString('correo_guardado') ?? '';
      final pass = prefs.getString('pass_guardado') ?? '';
      if (mounted) {
        setState(() {
          correoController.text = correo;
          contrasenaController.text = pass;
          recordar = true;
        });
      }
    }
  }

  /// Guardar o limpiar credenciales según la casilla "Recordar"
  Future<void> _guardarCredenciales() async {
    final prefs = await SharedPreferences.getInstance();
    if (recordar) {
      await prefs.setBool('recordar', true);
      await prefs.setString('correo_guardado', correoController.text.trim());
      await prefs.setString('pass_guardado', contrasenaController.text.trim());
    } else {
      await prefs.setBool('recordar', false);
      await prefs.remove('correo_guardado');
      await prefs.remove('pass_guardado');
    }
  }

  Future<void> entrar() async {
    final auth = Provider.of<AutenticacionViewModel>(context, listen: false);
    final ok = await auth.iniciarSesion(
      correoController.text.trim(),
      contrasenaController.text.trim(),
    );
    if (ok) {
      // Guardar credenciales si "Recordar" está activado
      await _guardarCredenciales();
      Navigator.pushReplacementNamed(context, '/inicio');
    } else {
      // Mostrar mensaje según el tipo de error
      String mensaje;
      IconData icono;
      switch (auth.errorLogin) {
        case 'sin_internet':
          mensaje = "Sin conexión a internet. Verifica tu red";
          icono = Icons.wifi_off_rounded;
          break;
        case 'credenciales':
          mensaje = "Correo o contraseña incorrectos";
          icono = Icons.error_outline;
          break;
        default:
          mensaje = "Error al iniciar sesión. Intenta de nuevo";
          icono = Icons.error_outline;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icono, color: Colors.red.shade300),
              const SizedBox(width: 12),
              Expanded(child: Text(mensaje)),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AutenticacionViewModel>(context);

    return Scaffold(
      body: Stack(
        children: [
          // Fondo con imagen
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/albahaca.jpg"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Overlay oscuro con gradiente
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.7),
                  const Color(0xFF0A1210).withOpacity(0.95),
                ],
              ),
            ),
          ),
          // Partículas animadas
          const ParticulasFondo(),
          // Formulario Login
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FadeTransition(
                opacity: fade,
                child: SlideTransition(
                  position: slide,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        width: 380,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 36,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.12),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: const Color(0xFF22C55E).withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.asset(
                                  "assets/images/icono.jpeg",
                                  height: 80,
                                  width: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "UniAgro",
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Sistema inteligente agrícola",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.5),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 32),
                            // Campo correo
                            _buildInput(
                              controller: correoController,
                              label: "Correo electrónico",
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),
                            // Campo contraseña
                            _buildInput(
                              controller: contrasenaController,
                              label: "Contraseña",
                              icon: Icons.lock_outline,
                              obscure: ocultar,
                              suffix: IconButton(
                                icon: Icon(
                                  ocultar
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.white54,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() => ocultar = !ocultar);
                                },
                              ),
                            ),
                            const SizedBox(height: 12),

                            // ✅ Casilla "Recordar"
                            GestureDetector(
                              onTap: () => setState(() => recordar = !recordar),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: recordar,
                                      onChanged: (v) =>
                                          setState(() => recordar = v ?? false),
                                      activeColor: const Color(0xFF22C55E),
                                      checkColor: Colors.white,
                                      side: BorderSide(
                                        color: Colors.white.withOpacity(0.3),
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    "Recordar mis datos",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (recordar)
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: const Color(0xFF22C55E).withOpacity(0.6),
                                      size: 16,
                                    ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),
                            // Botón login
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: auth.cargando ? null : entrar,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF22C55E),
                                  disabledBackgroundColor:
                                      const Color(0xFF22C55E).withOpacity(0.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 0,
                                ),
                                child: auth.cargando
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Text(
                                        "Iniciar sesión",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.white54, size: 20),
        suffixIcon: suffix,
        labelStyle: TextStyle(
          color: Colors.white.withOpacity(0.4),
          fontSize: 14,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF22C55E), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    correoController.dispose();
    contrasenaController.dispose();
    super.dispose();
  }
}