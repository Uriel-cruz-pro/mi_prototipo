import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/dispositivo_servicio.dart';
import '../viewmodels/autenticacion_viewmodel.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/particulas_fondo.dart';

class Dispositivo extends StatefulWidget {
  const Dispositivo({super.key});
  @override
  State<Dispositivo> createState() => _DispositivoState();
}

class _DispositivoState extends State<Dispositivo> {
  final servicio = DispositivoServicio();
  List<Map<String, dynamic>> dispositivos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    final auth = Provider.of<AutenticacionViewModel>(context, listen: false);
    if (auth.usuario == null) return;
    final datos = await servicio.obtenerDispositivos(auth.usuario!.id);
    if (mounted) setState(() { dispositivos = datos; cargando = false; });
  }

  void agregarDispositivo() {
    final nombreCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => LiquidGlassDialog(
        title: "Nuevo dispositivo",
        titleIcon: Icons.add_circle_outline_rounded,
        content: LiquidGlassInput(
          controller: nombreCtrl,
          label: "Nombre del dispositivo",
          icon: Icons.videocam_outlined,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancelar",
                  style: TextStyle(color: Colors.white.withOpacity(0.5)))),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text("Crear"),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              if (nombreCtrl.text.trim().isEmpty) return;
              final auth = Provider.of<AutenticacionViewModel>(context,
                  listen: false);
              if (auth.usuario == null) return;
              final codigo = await servicio.crearDispositivo(
                  usuarioId: auth.usuario!.id,
                  nombre: nombreCtrl.text.trim());
              Navigator.pop(ctx);
              cargar();
              if (codigo != null) {
                ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(
                    content: Row(children: [
                  const Icon(Icons.check_circle, color: Color(0xFF22C55E)),
                  const SizedBox(width: 12),
                  Expanded(child: Text("Dispositivo creado • Código: $codigo")),
                ])));
              }
            },
          ),
        ],
      ),
    );
  }

  void confirmarEliminar(String id, String nombre) {
    showDialog(
      context: context,
      builder: (ctx) => LiquidGlassDialog(
        title: "Eliminar dispositivo",
        titleIcon: Icons.warning_rounded,
        titleIconColor: const Color(0xFFEF4444),
        content: Text('¿Estás seguro de eliminar "$nombre"?',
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
              await servicio.eliminarDispositivo(id);
              cargar();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Row(children: [
                Icon(Icons.delete_rounded, color: Color(0xFFEF4444)),
                SizedBox(width: 12),
                Text("Dispositivo eliminado"),
              ])));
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Dispositivos",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(
                          "${dispositivos.length} cámara${dispositivos.length == 1 ? '' : 's'} vinculada${dispositivos.length == 1 ? '' : 's'}",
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
                        onTap: agregarDispositivo,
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
                            Icon(Icons.add_rounded,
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
        // Lista
        Expanded(
          child: dispositivos.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.videocam_off_rounded,
                      size: 64, color: Colors.white.withOpacity(0.15)),
                  const SizedBox(height: 16),
                  Text("No hay dispositivos vinculados",
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.4))),
                  const SizedBox(height: 8),
                  Text("Agrega una cámara para comenzar",
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.25))),
                ]))
              : RefreshIndicator(
                  onRefresh: cargar,
                  color: const Color(0xFF22C55E),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                    itemCount: dispositivos.length,
                    itemBuilder: (context, index) {
                      final d = dispositivos[index];
                      final conectado = d['estado'] == 'conectado';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LiquidGlassCard(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color: conectado
                                            ? const Color(0xFF22C55E)
                                                .withOpacity(0.15)
                                            : Colors.white.withOpacity(0.06),
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    child: Icon(Icons.videocam_rounded,
                                        color: conectado
                                            ? const Color(0xFF22C55E)
                                            : Colors.white.withOpacity(0.3),
                                        size: 22),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(d['nombre'] ?? 'Sin nombre',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight:
                                                      FontWeight.w600)),
                                          const SizedBox(height: 4),
                                          Row(children: [
                                            Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                    color: conectado
                                                        ? const Color(
                                                            0xFF22C55E)
                                                        : Colors.white
                                                            .withOpacity(
                                                                0.2),
                                                    shape:
                                                        BoxShape.circle)),
                                            const SizedBox(width: 6),
                                            Text(
                                                d['estado'] ??
                                                    'desconectado',
                                                style: TextStyle(
                                                    fontSize: 13,
                                                    color: conectado
                                                        ? const Color(
                                                            0xFF22C55E)
                                                        : Colors.white
                                                            .withOpacity(
                                                                0.35))),
                                          ]),
                                        ]),
                                  ),
                                  IconButton(
                                      icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.red.shade400
                                              .withOpacity(0.7),
                                          size: 22),
                                      onPressed: () => confirmarEliminar(
                                          d['id'].toString(),
                                          d['nombre'] ?? '')),
                                ]),
                                const SizedBox(height: 12),
                                // Código
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.04),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                      border: Border.all(
                                          color: const Color(0xFF22C55E)
                                              .withOpacity(0.08))),
                                  child: Row(children: [
                                    Icon(Icons.qr_code_rounded,
                                        size: 16,
                                        color:
                                            Colors.white.withOpacity(0.3)),
                                    const SizedBox(width: 8),
                                    Text(
                                        "Código: ${d['codigo'] ?? 'N/A'}",
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.white
                                                .withOpacity(0.4),
                                            fontFamily: 'monospace')),
                                  ]),
                                ),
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
}