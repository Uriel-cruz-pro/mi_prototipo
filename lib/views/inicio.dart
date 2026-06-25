import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/autenticacion_viewmodel.dart';
import '../widgets/particulas_fondo.dart';
import 'perfil_view.dart';
import 'administrador.dart';
import 'monitoreo.dart';
import 'galeria.dart';
import 'historial.dart';
import 'dispositivo.dart';
import 'asistente_view.dart';

class InicioView extends StatefulWidget {
  const InicioView({super.key});
  @override
  State<InicioView> createState() => _InicioViewState();
}

class _InicioViewState extends State<InicioView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AutenticacionViewModel>(context);
    final user = auth.usuario;
    final bool esAdmin = user?.rol == "admin";

    final List<_NavItem> navItems = [
      _NavItem(Icons.home_rounded, "Inicio"),
      _NavItem(Icons.videocam_rounded, "Monitoreo"),
      _NavItem(Icons.schedule_rounded, "Historial"),
      _NavItem(Icons.photo_library_rounded, "Galería"),
      _NavItem(Icons.eco_rounded, "Albaquita"),
      _NavItem(Icons.person_rounded, "Perfil"),
      if (esAdmin) _NavItem(Icons.group_rounded, "Usuarios"),
      if (esAdmin) _NavItem(Icons.router_rounded, "Dispositivos"),
    ];

    final List<Widget> paginas = [
      _PaginaInicio(nombre: user?.nombre ?? ""),
      const Monitoreo(),
      const Historial(),
      const Galeria(),
      const AsistenteView(),
      const PerfilView(),
      if (esAdmin) const Administrador(),
      if (esAdmin) const Dispositivo(),
    ];

    if (_currentIndex >= paginas.length) _currentIndex = 0;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      drawer: _buildDrawer(context, auth, user, esAdmin, navItems),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.3)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset("assets/images/icono.jpeg",
                  height: 28, width: 28, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 10),
          Text(navItems[_currentIndex].label,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
        ]),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: Colors.white.withOpacity(0.7)),
            tooltip: "Cerrar sesión",
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Cerrar sesión"),
                  content: const Text("¿Estás seguro de cerrar sesión?"),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text("Cancelar")),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        auth.cerrarSesion();
                        Navigator.pushReplacementNamed(context, "/login");
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600),
                      child: const Text("Salir"),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: paginas[_currentIndex],
      ),
      bottomNavigationBar: _buildBottomNav(navItems),
    );
  }

  Widget _buildBottomNav(List<_NavItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final selected = _currentIndex == i;
              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _currentIndex = i),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF22C55E).withOpacity(0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(items[i].icon,
                          size: 22,
                          color: selected
                              ? const Color(0xFF22C55E)
                              : Colors.white.withOpacity(0.4)),
                      const SizedBox(height: 4),
                      Text(items[i].label,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: selected
                                  ? const Color(0xFF22C55E)
                                  : Colors.white.withOpacity(0.4)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AutenticacionViewModel auth,
      dynamic user, bool esAdmin, List<_NavItem> navItems) {
    return Drawer(
      backgroundColor: const Color(0xFF0F1729),
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              bottom: 24, left: 20, right: 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF0B1120)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Avatar con foto de perfil
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF22C55E).withOpacity(0.4),
                  width: 2.5,
                ),
              ),
              child: CircleAvatar(
                radius: 32,
                backgroundColor: const Color(0xFF22C55E),
                backgroundImage: (user?.foto != null && user!.foto!.isNotEmpty)
                    ? NetworkImage(user.foto!)
                    : null,
                child: (user?.foto == null || user?.foto?.isEmpty == true)
                    ? Text(
                        user?.nombre.isNotEmpty == true
                            ? user!.nombre[0].toUpperCase()
                            : "U",
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white))
                    : null,
              ),
            ),
            const SizedBox(height: 14),
            Text(user?.nombre ?? "",
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 4),
            Text(user?.correo ?? "",
                style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6))),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: esAdmin
                      ? const Color(0xFFFBBF24).withOpacity(0.2)
                      : const Color(0xFF22C55E).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8)),
              child: Text(esAdmin ? "👑 Administrador" : "👤 Empleado",
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: esAdmin
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFF22C55E))),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: navItems.length,
            itemBuilder: (context, i) {
              final selected = _currentIndex == i;
              return Container(
                margin: const EdgeInsets.only(bottom: 4),
                child: ListTile(
                  leading: Icon(navItems[i].icon,
                      color: selected
                          ? const Color(0xFF22C55E)
                          : Colors.white.withOpacity(0.5),
                      size: 22),
                  title: Text(navItems[i].label,
                      style: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 14)),
                  selected: selected,
                  selectedTileColor: const Color(0xFF22C55E).withOpacity(0.08),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentIndex = i);
                  },
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text("UniAgro v1.0",
              style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.3))),
        ),
      ]),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

// ─── PÁGINA INICIO — DISEÑO LIQUID GLASS VERDE ─────────────────────────
class _PaginaInicio extends StatelessWidget {
  final String nombre;
  const _PaginaInicio({required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      // Partículas de fondo (como el login)
      const ParticulasFondo(),
      SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Saludo con glass
          _LiquidGlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.waving_hand_rounded,
                      color: Color(0xFF22C55E), size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Hola, $nombre",
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        const SizedBox(height: 4),
                        Text("Bienvenido al panel de control",
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.5))),
                      ]),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          // Stats cards — TODO VERDE
          Row(children: [
            Expanded(
                child: _StatCard(
                    icon: Icons.videocam_rounded,
                    label: "Monitoreo",
                    value: "Activo",
                    color: const Color(0xFF22C55E))),
            const SizedBox(width: 12),
            Expanded(
                child: _StatCard(
                    icon: Icons.photo_library_rounded,
                    label: "Galería",
                    value: "Fotos",
                    color: const Color(0xFF10B981))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: _StatCard(
                    icon: Icons.schedule_rounded,
                    label: "Historial",
                    value: "Sesiones",
                    color: const Color(0xFF059669))),
            const SizedBox(width: 12),
            Expanded(
                child: _StatCard(
                    icon: Icons.router_rounded,
                    label: "Dispositivos",
                    value: "Cámaras",
                    color: const Color(0xFF34D399))),
          ]),
          const SizedBox(height: 20),
          // Info card con glass
          _LiquidGlassCard(
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.eco_rounded,
                    color: Color(0xFF22C55E), size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Sistema Agrícola Inteligente",
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(
                          "Monitorea tus cultivos en tiempo real con cámaras inteligentes",
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.5))),
                    ]),
              ),
            ]),
          ),
        ]),
      ),
    ]);
  }
}

// ─── STAT CARD ──────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withOpacity(0.15))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(value,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: Colors.white.withOpacity(0.4))),
          ]),
        ),
      ),
    );
  }
}

// ─── LIQUID GLASS CARD — efecto cristal verde ───────────────────────────
class _LiquidGlassCard extends StatelessWidget {
  final Widget child;
  const _LiquidGlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.12)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF22C55E).withOpacity(0.05),
                blurRadius: 20,
                spreadRadius: 0,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}