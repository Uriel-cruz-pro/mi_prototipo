import 'dart:io';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/dispositivo_servicio.dart';
import '../viewmodels/autenticacion_viewmodel.dart';

class Monitoreo extends StatefulWidget {
  const Monitoreo({super.key});

  @override
  State<Monitoreo> createState() => _MonitoreoState();
}

class _MonitoreoState extends State<Monitoreo> {
  CameraController? camara;
  final supabase = Supabase.instance.client;
  final dispositivoServicio = DispositivoServicio();

  List<Map<String, dynamic>> dispositivos = [];
  Map<String, dynamic>? dispositivoSeleccionado;
  double zoom = 1;
  double zoomMax = 1;
  bool cargando = true;
  bool tomandoFoto = false;

  @override
  void initState() {
    super.initState();
    iniciarCamara();
    cargarDispositivos();
  }

  Future<void> iniciarCamara() async {
    try {
      final camaras = await availableCameras();
      if (camaras.isEmpty) {
        if (mounted) setState(() => cargando = false);
        return;
      }

      camara = CameraController(
        camaras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await camara!.initialize();
      zoomMax = await camara!.getMaxZoomLevel();

      if (mounted) setState(() => cargando = false);
    } catch (e) {
      print("Error cámara: $e");
      if (mounted) setState(() => cargando = false);
    }
  }

  Future<void> cargarDispositivos() async {
    final auth =
        Provider.of<AutenticacionViewModel>(context, listen: false);
    if (auth.usuario == null) return;

    final datos =
        await dispositivoServicio.obtenerDispositivos(auth.usuario!.id);
    if (mounted) setState(() => dispositivos = datos);
  }

  Future<void> tomarFoto() async {
    if (camara == null || tomandoFoto) return;

    setState(() => tomandoFoto = true);

    try {
      final foto = await camara!.takePicture();
      final archivo = File(foto.path);
      final ahora = DateTime.now();

      final nombre =
          "foto_${ahora.year}-${ahora.month}-${ahora.day}_${ahora.hour}-${ahora.minute}-${ahora.second}.jpg";
      final ruta = "${ahora.year}/${ahora.month}/${ahora.day}/$nombre";

      await supabase.storage.from('monitoreo').upload(ruta, archivo);

      final url = supabase.storage.from('monitoreo').getPublicUrl(ruta);

      await supabase.from('fotos').insert({
        'fecha': ahora.toIso8601String(),
        'id_planta': '1',
        'ruta_foto': url,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF22C55E)),
              SizedBox(width: 12),
              Text("Foto guardada exitosamente"),
            ],
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Color(0xFFEF4444)),
              const SizedBox(width: 12),
              Expanded(child: Text("Error al guardar: $e")),
            ],
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => tomandoFoto = false);
    }
  }

  Future<void> cambiarZoom(double valor) async {
    zoom += valor;
    if (zoom < 1) zoom = 1;
    if (zoom > zoomMax) zoom = zoomMax;
    await camara!.setZoomLevel(zoom);
    setState(() {});
  }

  void mostrarDispositivos() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1729).withOpacity(0.9),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Indicador
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                "Dispositivos vinculados",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              if (dispositivos.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    "No hay dispositivos vinculados",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                ),
              ...dispositivos.map((d) {
                final selected =
                    dispositivoSeleccionado?['id'] == d['id'];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF22C55E).withOpacity(0.1)
                        : Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFF22C55E).withOpacity(0.3)
                          : Colors.white.withOpacity(0.06),
                    ),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color:
                            const Color(0xFF22C55E).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.videocam_rounded,
                        color: Color(0xFF22C55E),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      d['nombre'] ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: d['estado'] == 'conectado'
                                ? const Color(0xFF22C55E)
                                : Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(
                          d['estado'] ?? 'desconectado',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    trailing: selected
                        ? const Icon(Icons.check_circle,
                            color: Color(0xFF22C55E), size: 20)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onTap: () {
                      setState(() => dispositivoSeleccionado = d);
                      Navigator.pop(context);
                    },
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    camara?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF22C55E)),
            SizedBox(height: 16),
            Text(
              "Iniciando cámara...",
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      );
    }

    if (camara == null || !camara!.value.isInitialized) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam_off_rounded,
              size: 64,
              color: Colors.white.withOpacity(0.15),
            ),
            const SizedBox(height: 16),
            Text(
              "Cámara no disponible",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        // Vista de cámara
        Positioned.fill(
          child: ClipRRect(
            child: CameraPreview(camara!),
          ),
        ),
        // Overlay superior
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.transparent,
                ],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Nombre dispositivo
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dispositivoSeleccionado == null
                            ? "Cámara local"
                            : dispositivoSeleccionado!['nombre'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Botón dispositivos
                Material(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: mostrarDispositivos,
                    borderRadius: BorderRadius.circular(10),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.switch_video_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Controles inferiores
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  border: Border(top: BorderSide(color: const Color(0xFF22C55E).withOpacity(0.12))),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Botones de control
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Zoom out
                        Material(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () => cambiarZoom(-0.5),
                            borderRadius: BorderRadius.circular(12),
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: Icon(Icons.zoom_out_rounded,
                                  color: Colors.white, size: 24),
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Captura
                        GestureDetector(
                          onTap: tomarFoto,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                            ),
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: tomandoFoto ? 28 : 58,
                                height: tomandoFoto ? 28 : 58,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E),
                                  borderRadius: BorderRadius.circular(
                                      tomandoFoto ? 8 : 30),
                                ),
                                child: tomandoFoto
                                    ? const Center(
                                        child: SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.camera_alt_rounded,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Zoom in
                        Material(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () => cambiarZoom(0.5),
                            borderRadius: BorderRadius.circular(12),
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: Icon(Icons.zoom_in_rounded,
                                  color: Colors.white, size: 24),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Slider zoom
                    Row(
                      children: [
                        Text(
                          "${zoom.toStringAsFixed(1)}x",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderThemeData(
                              activeTrackColor: const Color(0xFF22C55E),
                              inactiveTrackColor:
                                  Colors.white.withOpacity(0.15),
                              thumbColor: const Color(0xFF22C55E),
                              overlayColor:
                                  const Color(0xFF22C55E).withOpacity(0.2),
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 7,
                              ),
                            ),
                            child: Slider(
                              value: zoom,
                              min: 1,
                              max: zoomMax,
                              onChanged: (v) {
                                camara!.setZoomLevel(v);
                                setState(() => zoom = v);
                              },
                            ),
                          ),
                        ),
                        Text(
                          "${zoomMax.toStringAsFixed(1)}x",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}