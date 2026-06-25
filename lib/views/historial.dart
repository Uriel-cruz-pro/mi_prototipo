import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/historial_servicio.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/particulas_fondo.dart';

class Historial extends StatefulWidget {
  const Historial({super.key});
  @override
  State<Historial> createState() => _HistorialState();
}

class _HistorialState extends State<Historial> {
  final servicio = HistorialServicio();
  List<Map<String, dynamic>> datos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    limpiarHistorial();
    cargar();
  }

  Future<void> cargar() async {
    final resultado = await servicio.obtenerHistorial();
    if (mounted) {
      setState(() {
        datos = resultado;
        cargando = false;
      });
    }
  }

  void limpiarHistorial() async {
    await servicio.eliminarHistorialViejo();
  }

  void eliminar(dynamic item) async {
    await servicio.eliminarHistorial(item['id']);
    cargar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(children: [
          Icon(Icons.delete_rounded, color: Color(0xFFEF4444)),
          SizedBox(width: 12),
          Text("Registro eliminado"),
        ]),
      ),
    );
  }

  String _formatearFecha(String? fecha) {
    if (fecha == null) return '';
    try {
      final dt = DateTime.parse(fecha);
      final dia = dt.day.toString().padLeft(2, '0');
      final mes = dt.month.toString().padLeft(2, '0');
      final anio = dt.year;
      final hora = dt.hour.toString().padLeft(2, '0');
      final minuto = dt.minute.toString().padLeft(2, '0');
      return "$dia/$mes/$anio a las $hora:$minuto";
    } catch (e) {
      return fecha;
    }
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
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Historial",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(
                        "${datos.length} sesión${datos.length == 1 ? '' : 'es'} registrada${datos.length == 1 ? '' : 's'}",
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.4))),
                  ]),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color:
                              const Color(0xFF22C55E).withOpacity(0.15))),
                  child: const Row(children: [
                    Icon(Icons.schedule_rounded,
                        color: Color(0xFF22C55E), size: 16),
                    SizedBox(width: 6),
                    Text("7 días",
                        style: TextStyle(
                            color: Color(0xFF22C55E),
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        // Lista
        Expanded(
          child: datos.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.history_toggle_off_rounded,
                        size: 64, color: Colors.white.withOpacity(0.15)),
                    const SizedBox(height: 16),
                    Text("No hay historial reciente",
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.4))),
                    const SizedBox(height: 8),
                    Text("Las sesiones aparecerán aquí",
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
                    itemCount: datos.length,
                    itemBuilder: (context, index) {
                      final item = datos[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LiquidGlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(14),
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E)
                                      .withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.login_rounded,
                                  color: Color(0xFF22C55E), size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(item['correo'] ?? '',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(
                                        _formatearFecha(
                                            item['fecha']?.toString()),
                                        style: TextStyle(
                                            color: Colors.white
                                                .withOpacity(0.35),
                                            fontSize: 12)),
                                  ]),
                            ),
                            IconButton(
                              icon: Icon(Icons.close_rounded,
                                  color: Colors.white.withOpacity(0.2),
                                  size: 18),
                              onPressed: () => eliminar(item),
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