import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/asistente_servicio.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/particulas_fondo.dart';

class AsistenteView extends StatefulWidget {
  const AsistenteView({super.key});
  @override
  State<AsistenteView> createState() => _AsistenteViewState();
}

class _AsistenteViewState extends State<AsistenteView> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _servicio = AsistenteServicio();
  final List<_Mensaje> _mensajes = [];
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    // Mensaje de bienvenida
    _mensajes.add(_Mensaje(
      texto:
          "¡Hola! 🌿 Soy **Albaquita**, tu asistente agrícola inteligente.\n\n"
          "Puedo ayudarte con:\n"
          "• 🌱 Cultivos y siembra\n"
          "• 💧 Riego y fertilización\n"
          "• 🐛 Control de plagas\n"
          "• 📊 Monitoreo de cultivos\n\n"
          "¿En qué puedo ayudarte?",
      esUsuario: false,
      hora: _horaActual(),
    ));
  }

  String _horaActual() {
    final now = DateTime.now();
    return "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
  }

  Future<void> _enviar() async {
    final texto = _controller.text.trim();
    if (texto.isEmpty || _enviando) return;

    _controller.clear();
    setState(() {
      _mensajes.add(_Mensaje(
          texto: texto, esUsuario: true, hora: _horaActual()));
      _enviando = true;
    });
    _scrollAbajo();

    final respuesta = await _servicio.enviarMensaje(texto);

    setState(() {
      _mensajes.add(_Mensaje(
          texto: respuesta, esUsuario: false, hora: _horaActual()));
      _enviando = false;
    });
    _scrollAbajo();
  }

  void _scrollAbajo() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _reiniciarChat() {
    showDialog(
      context: context,
      builder: (ctx) => LiquidGlassDialog(
        title: "Nueva conversación",
        titleIcon: Icons.refresh_rounded,
        content: Text("¿Iniciar una nueva conversación con Albaquita?",
            style: TextStyle(color: Colors.white.withOpacity(0.7))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancelar",
                  style: TextStyle(color: Colors.white.withOpacity(0.5)))),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _servicio.reiniciarChat();
              setState(() {
                _mensajes.clear();
                _mensajes.add(_Mensaje(
                  texto: "¡Hola de nuevo! 🌿 ¿En qué puedo ayudarte?",
                  esUsuario: false,
                  hora: _horaActual(),
                ));
              });
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: const Text("Reiniciar"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      const ParticulasFondo(),
      Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(children: [
            // Avatar de Albaquita
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: const Color(0xFF22C55E).withOpacity(0.4),
                      width: 2)),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFF064E3B),
                child: Text("🌿", style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Albaquita",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    Row(children: [
                      Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                              color: Color(0xFF22C55E),
                              shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text("Asistente agrícola",
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.5))),
                    ]),
                  ]),
            ),
            // Botón reiniciar
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Material(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: _reiniciarChat,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFF22C55E)
                                  .withOpacity(0.12))),
                      child: const Icon(Icons.refresh_rounded,
                          color: Color(0xFF22C55E), size: 20),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),

        // Lista de mensajes
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _mensajes.length + (_enviando ? 1 : 0),
            itemBuilder: (context, index) {
              // Indicador de escritura
              if (index == _mensajes.length && _enviando) {
                return _buildTypingIndicator();
              }
              return _buildMensaje(_mensajes[index]);
            },
          ),
        ),

        // Input
        _buildInput(),
      ]),
    ]);
  }

  Widget _buildMensaje(_Mensaje msg) {
    final esUser = msg.esUsuario;
    return Padding(
      padding: EdgeInsets.only(
        bottom: 12,
        left: esUser ? 48 : 0,
        right: esUser ? 0 : 48,
      ),
      child: Row(
        mainAxisAlignment:
            esUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!esUser) ...[
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: const Color(0xFF22C55E).withOpacity(0.3))),
              child: const CircleAvatar(
                  radius: 14,
                  backgroundColor: Color(0xFF064E3B),
                  child: Text("🌿", style: TextStyle(fontSize: 12))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: esUser
                        ? const Color(0xFF22C55E).withOpacity(0.15)
                        : Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(esUser ? 18 : 4),
                      bottomRight: Radius.circular(esUser ? 4 : 18),
                    ),
                    border: Border.all(
                      color: esUser
                          ? const Color(0xFF22C55E).withOpacity(0.2)
                          : Colors.white.withOpacity(0.08),
                    ),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFormattedText(msg.texto, esUser),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Text(msg.hora,
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white.withOpacity(0.3))),
                        ),
                      ]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Formatea texto con **negritas** y viñetas (•)
  Widget _buildFormattedText(String texto, bool esUser) {
    final spans = <TextSpan>[];
    final partes = texto.split('**');
    for (int i = 0; i < partes.length; i++) {
      spans.add(TextSpan(
        text: partes[i],
        style: TextStyle(
          color: Colors.white.withOpacity(esUser ? 0.95 : 0.85),
          fontSize: 14,
          height: 1.5,
          fontWeight: i.isOdd ? FontWeight.w700 : FontWeight.w400,
        ),
      ));
    }
    return RichText(text: TextSpan(children: spans));
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 48),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: const Color(0xFF22C55E).withOpacity(0.3))),
          child: const CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFF064E3B),
              child: Text("🌿", style: TextStyle(fontSize: 12))),
        ),
        const SizedBox(width: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(18),
                ),
                border:
                    Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                _TypingDot(delay: 0),
                const SizedBox(width: 4),
                _TypingDot(delay: 200),
                const SizedBox(width: 4),
                _TypingDot(delay: 400),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: const Color(0xFF22C55E).withOpacity(0.12)),
            ),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  style:
                      const TextStyle(color: Colors.white, fontSize: 15),
                  maxLines: 4,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: "Pregúntale a Albaquita...",
                    hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                  ),
                  onSubmitted: (_) => _enviar(),
                ),
              ),
              // Botón enviar
              Material(
                color: _enviando
                    ? Colors.white.withOpacity(0.06)
                    : const Color(0xFF22C55E),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: _enviando ? null : _enviar,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    child: _enviando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Color(0xFF22C55E),
                                strokeWidth: 2))
                        : const Icon(Icons.send_rounded,
                            color: Colors.white, size: 20),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ─── MODELO DE MENSAJE ──────────────────────────────────────────────
class _Mensaje {
  final String texto;
  final bool esUsuario;
  final String hora;
  _Mensaje({required this.texto, required this.esUsuario, required this.hora});
}

// ─── ANIMACIÓN DE ESCRITURA (3 puntos) ──────────────────────────────
class _TypingDot extends StatefulWidget {
  final int delay;
  const _TypingDot({required this.delay});
  @override
  State<_TypingDot> createState() => _TypingDotState();
}

class _TypingDotState extends State<_TypingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: const Color(0xFF22C55E).withOpacity(_animation.value),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
