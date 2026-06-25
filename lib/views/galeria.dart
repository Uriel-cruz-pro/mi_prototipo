import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/particulas_fondo.dart';

class Galeria extends StatefulWidget {
  const Galeria({super.key});
  @override
  State<Galeria> createState() => _GaleriaState();
}

class _GaleriaState extends State<Galeria> {
  final SupabaseClient cliente = Supabase.instance.client;
  List fotos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarFotos();
  }

  Future<void> cargarFotos() async {
    try {
      final respuesta = await cliente
          .from('fotos')
          .select()
          .order('fecha', ascending: false);
      if (mounted) setState(() { fotos = respuesta; cargando = false; });
    } catch (e) {
      print("Error galeria: $e");
      if (mounted) setState(() => cargando = false);
    }
  }

  Future<void> borrarFoto(dynamic foto) async {
    showDialog(
      context: context,
      builder: (ctx) => LiquidGlassDialog(
        title: "Eliminar imagen",
        titleIcon: Icons.warning_rounded,
        titleIconColor: const Color(0xFFEF4444),
        content: Text("¿Estás seguro de eliminar esta imagen?",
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
              try {
                await cliente.from('fotos').delete().eq('id', foto['id']);
                cargarFotos();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Row(children: [
                  Icon(Icons.check_circle, color: Color(0xFF22C55E)),
                  SizedBox(width: 12),
                  Text("Imagen eliminada"),
                ])));
              } catch (e) {
                print("Error borrar: $e");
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

  void verImagen(String url, String? fecha) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                    color: const Color(0xFF0F1729).withOpacity(0.9),
                    border: Border.all(
                        color:
                            const Color(0xFF22C55E).withOpacity(0.12))),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          fecha != null
                              ? _formatearFecha(fecha)
                              : "Vista previa",
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14)),
                      IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white70, size: 22),
                          onPressed: () => Navigator.pop(context)),
                    ]),
              ),
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20)),
                child: Image.network(url,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                          height: 300,
                          color: const Color(0xFF1A2332),
                          child: const Center(
                              child: CircularProgressIndicator(
                                  color: Color(0xFF22C55E))));
                    },
                    errorBuilder: (context, error, stack) => Container(
                        height: 200,
                        color: const Color(0xFF1A2332),
                        child: Center(
                            child: Icon(Icons.broken_image_rounded,
                                color: Colors.white.withOpacity(0.3),
                                size: 48)))),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  String _formatearFecha(String fecha) {
    try {
      final dt = DateTime.parse(fecha);
      final dia = dt.day.toString().padLeft(2, '0');
      final mes = dt.month.toString().padLeft(2, '0');
      final anio = dt.year;
      final hora = dt.hour.toString().padLeft(2, '0');
      final minuto = dt.minute.toString().padLeft(2, '0');
      return "$dia/$mes/$anio $hora:$minuto";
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
                    const Text("Galería",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(
                        "${fotos.length} imagen${fotos.length == 1 ? '' : 'es'} guardada${fotos.length == 1 ? '' : 's'}",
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
                    Icon(Icons.photo_library_rounded,
                        color: Color(0xFF22C55E), size: 16),
                    SizedBox(width: 6),
                    Text("Monitoreo",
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
        // Grid
        Expanded(
          child: fotos.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.photo_camera_back_rounded,
                      size: 64, color: Colors.white.withOpacity(0.15)),
                  const SizedBox(height: 16),
                  Text("No hay imágenes",
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.4))),
                  const SizedBox(height: 8),
                  Text("Las capturas del monitoreo aparecerán aquí",
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.25))),
                ]))
              : RefreshIndicator(
                  onRefresh: cargarFotos,
                  color: const Color(0xFF22C55E),
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.85),
                    itemCount: fotos.length,
                    itemBuilder: (context, index) {
                      final foto = fotos[index];
                      return GestureDetector(
                        onTap: () => verImagen(
                            foto['ruta_foto'], foto['fecha']?.toString()),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                            child: Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                      color: const Color(0xFF22C55E)
                                          .withOpacity(0.1))),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Stack(fit: StackFit.expand, children: [
                                  Image.network(foto['ruta_foto'],
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, progress) {
                                        if (progress == null) return child;
                                        return Container(
                                            color: Colors.white
                                                .withOpacity(0.04),
                                            child: const Center(
                                                child: SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child:
                                                        CircularProgressIndicator(
                                                            color: Color(
                                                                0xFF22C55E),
                                                            strokeWidth:
                                                                2))));
                                      },
                                      errorBuilder:
                                          (context, error, stack) =>
                                              Container(
                                                  color: Colors.white
                                                      .withOpacity(0.04),
                                                  child: Center(
                                                      child: Icon(
                                                          Icons
                                                              .broken_image_rounded,
                                                          color: Colors.white
                                                              .withOpacity(
                                                                  0.2),
                                                          size: 32)))),
                                  // Overlay gradient
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.7),
                                          ])),
                                      child: Text(
                                          foto['fecha'] != null
                                              ? _formatearFecha(
                                                  foto['fecha'].toString())
                                              : '',
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 11)),
                                    ),
                                  ),
                                  // Botón eliminar
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(
                                            sigmaX: 8, sigmaY: 8),
                                        child: Material(
                                          color:
                                              Colors.black.withOpacity(0.3),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: InkWell(
                                            onTap: () => borrarFoto(foto),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: const Padding(
                                                padding: EdgeInsets.all(6),
                                                child: Icon(
                                                    Icons
                                                        .delete_outline_rounded,
                                                    color: Colors.white70,
                                                    size: 16)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ]),
                              ),
                            ),
                          ),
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