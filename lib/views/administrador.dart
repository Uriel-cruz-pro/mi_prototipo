import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/administrador_servicio.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/particulas_fondo.dart';

class Administrador extends StatefulWidget {
  const Administrador({super.key});
  @override
  State<Administrador> createState() => _AdministradorState();
}

class _AdministradorState extends State<Administrador> {
  final servicio = AdministradorServicio();
  List<Map<String, dynamic>> usuarios = [];
  bool cargando = true;
  Map<String, int> conteo = {'total': 0, 'admins': 0, 'empleados': 0};

  @override
  void initState() {
    super.initState();
    cargarUsuarios();
  }

  Future<void> cargarUsuarios() async {
    final resultado = await servicio.obtenerUsuarios();
    final c = await servicio.contarPorRol();
    if (mounted) setState(() { usuarios = resultado; conteo = c; cargando = false; });
  }

  void confirmarEliminar(String id, String nombre) {
    showDialog(
      context: context,
      builder: (ctx) => LiquidGlassDialog(
        title: "Eliminar usuario",
        titleIcon: Icons.warning_rounded,
        titleIconColor: const Color(0xFFEF4444),
        content: Text('¿Eliminar a "$nombre"?\nEsta acción no se puede deshacer.',
            style: TextStyle(color: Colors.white.withOpacity(0.7))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancelar",
                  style: TextStyle(color: Colors.white.withOpacity(0.5)))),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await servicio.eliminarUsuario(id);
              if (ok) {
                cargarUsuarios();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Row(children: [
                    Icon(Icons.check_circle, color: Color(0xFF22C55E)),
                    SizedBox(width: 12), Text("Usuario eliminado"),
                  ])));
                }
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );
  }

  void confirmarCambioRol(String id, String nombre, String rolActual) {
    final nuevoRol = rolActual == 'admin' ? 'empleado' : 'admin';
    final nuevoRolTexto = nuevoRol == 'admin' ? 'Administrador' : 'Empleado';

    showDialog(
      context: context,
      builder: (ctx) => LiquidGlassDialog(
        title: "Cambiar rol",
        titleIcon: Icons.swap_horiz_rounded,
        content: Text('¿Cambiar a "$nombre" a $nuevoRolTexto?',
            style: TextStyle(color: Colors.white.withOpacity(0.7))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancelar",
                  style: TextStyle(color: Colors.white.withOpacity(0.5)))),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await servicio.cambiarRol(id, nuevoRol);
              if (ok) {
                cargarUsuarios();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Row(children: [
                    const Icon(Icons.check_circle, color: Color(0xFF22C55E)),
                    const SizedBox(width: 12),
                    Text("Rol cambiado a $nuevoRolTexto"),
                  ])));
                }
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: Text("Cambiar a $nuevoRolTexto"),
          ),
        ],
      ),
    );
  }

  void mostrarAgregar() {
    final nombreCtrl = TextEditingController();
    final correoCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    String rolSel = "empleado";
    bool creando = false;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(builder: (context, setDState) {
          return AlertDialog(
            backgroundColor: Colors.transparent,
            contentPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24)),
            content: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                      color: const Color(0xFF0F1729).withOpacity(0.92),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color:
                              const Color(0xFF22C55E).withOpacity(0.15)),
                      boxShadow: [
                        BoxShadow(
                            color: const Color(0xFF22C55E).withOpacity(0.06),
                            blurRadius: 30),
                      ]),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Title
                        Row(children: [
                          Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E)
                                      .withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.person_add_rounded,
                                  color: Color(0xFF22C55E), size: 22)),
                          const SizedBox(width: 12),
                          const Text("Nuevo usuario",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18)),
                        ]),
                        const SizedBox(height: 20),
                        // Campos
                        LiquidGlassInput(
                            controller: nombreCtrl,
                            label: "Nombre completo",
                            icon: Icons.person_outline_rounded),
                        const SizedBox(height: 14),
                        LiquidGlassInput(
                            controller: correoCtrl,
                            label: "Correo electrónico",
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 14),
                        LiquidGlassInput(
                            controller: passwordCtrl,
                            label: "Contraseña",
                            icon: Icons.lock_outline_rounded,
                            obscure: true),
                        const SizedBox(height: 14),
                        // Dropdown rol
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: BackdropFilter(
                            filter:
                                ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 4),
                              decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: const Color(0xFF22C55E)
                                          .withOpacity(0.1))),
                              child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                value: rolSel,
                                isExpanded: true,
                                dropdownColor:
                                    const Color(0xFF0F1729),
                                icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color:
                                        Colors.white.withOpacity(0.4)),
                                items: const [
                                  DropdownMenuItem(
                                      value: "empleado",
                                      child: Row(children: [
                                        Icon(Icons.person_outline,
                                            color: Color(0xFF22C55E),
                                            size: 18),
                                        SizedBox(width: 10),
                                        Text("Empleado",
                                            style: TextStyle(
                                                color: Colors.white)),
                                      ])),
                                  DropdownMenuItem(
                                      value: "admin",
                                      child: Row(children: [
                                        Icon(
                                            Icons
                                                .admin_panel_settings,
                                            color: Color(0xFFFBBF24),
                                            size: 18),
                                        SizedBox(width: 10),
                                        Text("Administrador",
                                            style: TextStyle(
                                                color: Colors.white)),
                                      ])),
                                ],
                                onChanged: (v) =>
                                    setDState(() => rolSel = v!),
                              )),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Botones
                        Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogCtx),
                                  child: Text("Cancelar",
                                      style: TextStyle(
                                          color: Colors.white
                                              .withOpacity(0.5)))),
                              ElevatedButton.icon(
                                icon: creando
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child:
                                            CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2))
                                    : const Icon(Icons.save_rounded,
                                        size: 18),
                                label: Text(
                                    creando ? "Creando..." : "Guardar"),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        const Color(0xFF22C55E),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12))),
                                onPressed: creando
                                    ? null
                                    : () async {
                                        if (nombreCtrl.text
                                                .trim()
                                                .isEmpty ||
                                            correoCtrl.text
                                                .trim()
                                                .isEmpty ||
                                            passwordCtrl.text
                                                .trim()
                                                .isEmpty) {
                                          ScaffoldMessenger.of(
                                                  this.context)
                                              .showSnackBar(const SnackBar(
                                                  content: Row(
                                                      children: [
                                                Icon(Icons.error_outline,
                                                    color: Color(
                                                        0xFFEF4444)),
                                                SizedBox(width: 12),
                                                Text(
                                                    "Completa todos los campos"),
                                              ])));
                                          return;
                                        }
                                        // Validar contraseña mínimo 6 caracteres
                                        if (passwordCtrl.text.trim().length < 6) {
                                          ScaffoldMessenger.of(
                                                  this.context)
                                              .showSnackBar(const SnackBar(
                                                  content: Row(
                                                      children: [
                                                Icon(Icons.error_outline,
                                                    color: Color(
                                                        0xFFEF4444)),
                                                SizedBox(width: 12),
                                                Expanded(child: Text(
                                                    "La contraseña debe tener al menos 6 caracteres")),
                                              ])));
                                          return;
                                        }
                                        setDState(() => creando = true);
                                        final error =
                                            await servicio.crearUsuario(
                                                nombre: nombreCtrl.text
                                                    .trim(),
                                                correo: correoCtrl.text
                                                    .trim(),
                                                password: passwordCtrl
                                                    .text
                                                    .trim(),
                                                rol: rolSel);
                                        setDState(
                                            () => creando = false);
                                        if (error == null) {
                                          Navigator.pop(dialogCtx);
                                          cargarUsuarios();
                                          if (mounted) {
                                            ScaffoldMessenger.of(
                                                    this.context)
                                                .showSnackBar(
                                                    const SnackBar(
                                                        content: Row(
                                                            children: [
                                                  Icon(Icons.check_circle,
                                                      color: Color(
                                                          0xFF22C55E)),
                                                  SizedBox(width: 12),
                                                  Text(
                                                      "Usuario creado exitosamente"),
                                                ])));
                                          }
                                        } else {
                                          ScaffoldMessenger.of(
                                                  this.context)
                                              .showSnackBar(SnackBar(
                                                  content: Row(
                                                      children: [
                                                const Icon(
                                                    Icons.error_outline,
                                                    color: Color(
                                                        0xFFEF4444)),
                                                const SizedBox(
                                                    width: 12),
                                                Expanded(
                                                    child: Text(error)),
                                              ])));
                                        }
                                      },
                              ),
                            ]),
                      ]),
                ),
              ),
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFF22C55E)));
    }

    return Stack(children: [
      const ParticulasFondo(),
      Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Usuarios",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(
                          "${conteo['total']} usuario${conteo['total'] == 1 ? '' : 's'}",
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.4))),
                    ]),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Material(
                      color: const Color(0xFF22C55E).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: mostrarAgregar,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: const Color(0xFF22C55E)
                                      .withOpacity(0.15))),
                          child: const Row(children: [
                            Icon(Icons.person_add_rounded,
                                color: Color(0xFF22C55E), size: 20),
                            SizedBox(width: 6),
                            Text("Agregar",
                                style: TextStyle(
                                    color: Color(0xFF22C55E),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
        ),

        // Badges
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(children: [
            _glassBadge(
                "👑 ${conteo['admins']} Admin${conteo['admins'] == 1 ? '' : 's'}",
                const Color(0xFFFBBF24)),
            const SizedBox(width: 10),
            _glassBadge(
                "👤 ${conteo['empleados']} Empleado${conteo['empleados'] == 1 ? '' : 's'}",
                const Color(0xFF22C55E)),
          ]),
        ),

        // Lista
        Expanded(
          child: usuarios.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.group_off_rounded,
                      size: 64, color: Colors.white.withOpacity(0.15)),
                  const SizedBox(height: 16),
                  Text("No hay usuarios",
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.4))),
                ]))
              : RefreshIndicator(
                  onRefresh: cargarUsuarios,
                  color: const Color(0xFF22C55E),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 4),
                    itemCount: usuarios.length,
                    itemBuilder: (context, index) {
                      final u = usuarios[index];
                      final esAdmin = u['rol'] == 'admin';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LiquidGlassCard(
                          borderRadius: 18,
                          child: Row(children: [
                            // Avatar
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      colors: esAdmin
                                          ? [
                                              const Color(0xFFFBBF24),
                                              const Color(0xFFF59E0B)
                                            ]
                                          : [
                                              const Color(0xFF22C55E),
                                              const Color(0xFF16A34A)
                                            ]),
                                  borderRadius: BorderRadius.circular(14)),
                              child: Center(
                                  child: Text(
                                      (u['nombre'] ?? 'U')[0].toUpperCase(),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700))),
                            ),
                            const SizedBox(width: 14),
                            // Info
                            Expanded(
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(u['nombre'] ?? '',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15)),
                                    const SizedBox(height: 4),
                                    Text(u['correo'] ?? '',
                                        style: TextStyle(
                                            color: Colors.white
                                                .withOpacity(0.4),
                                            fontSize: 13)),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                          color: esAdmin
                                              ? const Color(0xFFFBBF24)
                                                  .withOpacity(0.15)
                                              : const Color(0xFF22C55E)
                                                  .withOpacity(0.12),
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: Text(
                                          esAdmin
                                              ? "👑 Administrador"
                                              : "👤 Empleado",
                                          style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: esAdmin
                                                  ? const Color(0xFFFBBF24)
                                                  : const Color(
                                                      0xFF22C55E))),
                                    ),
                                  ]),
                            ),
                            // Acciones
                            Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                      icon: Icon(Icons.swap_horiz_rounded,
                                          color:
                                              Colors.white.withOpacity(0.4),
                                          size: 22),
                                      tooltip: "Cambiar rol",
                                      onPressed: () => confirmarCambioRol(
                                          u['id'].toString(),
                                          u['nombre'] ?? '',
                                          u['rol'] ?? 'empleado')),
                                  IconButton(
                                      icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.red.shade400
                                              .withOpacity(0.6),
                                          size: 22),
                                      tooltip: "Eliminar",
                                      onPressed: () => confirmarEliminar(
                                          u['id'].toString(),
                                          u['nombre'] ?? '')),
                                ]),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ]),
    ]);
  }

  Widget _glassBadge(String text, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.15))),
          child: Text(text,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}