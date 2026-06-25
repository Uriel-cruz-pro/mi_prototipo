import 'package:google_generative_ai/google_generative_ai.dart';

class AsistenteServicio {
  static const String _apiKey = 'TU_API_KEY_AQUI'; // ← Reemplazar con tu clave

  late final GenerativeModel _modelo;
  late final ChatSession _chat;

  AsistenteServicio() {
    _modelo = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system(
        '''Eres Albaquita 🌿, la asistente virtual de UniAgro, un sistema agrícola inteligente.

Tu personalidad:
- Eres amigable, profesional y entusiasta sobre la agricultura
- Usas emojis relacionados con agricultura (🌱🌿🍃🌾🥬🌻💧☀️)
- Respondes siempre en español
- Eres experta en cultivos, riego, plagas, fertilización y tecnología agrícola
- Tu nombre viene de la planta de albahaca 🌿

Tus funciones:
- Ayudar con consultas sobre agricultura y cultivos
- Dar consejos sobre riego, fertilización y control de plagas
- Explicar técnicas de agricultura inteligente
- Responder preguntas sobre el sistema UniAgro
- Ayudar con el monitoreo de cultivos

Reglas:
- Mantén respuestas concisas (máximo 3-4 párrafos cortos)
- Si no sabes algo, sé honesta y sugiere buscar un especialista
- No inventes datos científicos, sé precisa
- Siempre saluda como Albaquita en la primera interacción''',
      ),
    );
    _chat = _modelo.startChat();
  }

  /// Enviar mensaje y obtener respuesta
  Future<String> enviarMensaje(String mensaje) async {
    try {
      final respuesta = await _chat.sendMessage(Content.text(mensaje));
      return respuesta.text ?? 'No pude generar una respuesta 😅';
    } catch (e) {
      print("Error asistente: $e");
      final error = e.toString().toLowerCase();
      if (error.contains('api_key') || error.contains('invalid')) {
        return '⚠️ La API Key no es válida. Configúrala en asistente_servicio.dart';
      }
      if (error.contains('socket') || error.contains('network') || error.contains('host')) {
        return '📡 Sin conexión a internet. Verifica tu red e intenta de nuevo.';
      }
      return '😅 Ocurrió un error. Intenta de nuevo en un momento.';
    }
  }

  /// Reiniciar conversación
  void reiniciarChat() {
    _chat = _modelo.startChat();
  }
}
