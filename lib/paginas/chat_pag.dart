import 'package:flutter/material.dart';
import 'package:foodmind_integrador/config/openai_service.dart';

// Modelo para representar un mensaje en el chat
class ChatMessage {
  final String text;
  final bool isUser;
  final bool isLoading; // Para mostrar un indicador de carga

  ChatMessage({
    required this.text,
    required this.isUser,
    this.isLoading = false,
  });
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [
    ChatMessage(
      text:
          'Hola, soy FoodMind IA, tu asistente virtual de cocina. ¿En qué puedo ayudarte hoy?',
      isUser: false,
    ),
  ];
  late final OpenAIService _aiService;

  @override
  void initState() {
    super.initState();
    _aiService = OpenAIService();
  }

  // Envía el mensaje a la IA y recibe la respuesta
  Future<void> _sendMessage() async {
    if (_controller.text.isEmpty) {
      return;
    }

    final userMessage = _controller.text;

    // Añade el mensaje del usuario y un indicador de carga
    setState(() {
      _messages.insert(0, ChatMessage(text: userMessage, isUser: true));
      _messages.insert(0, ChatMessage(text: '...', isUser: false, isLoading: true));
    });

    _controller.clear();

    try {
      // Envía el mensaje a la IA mediante AIService
      final aiResponse = await _aiService.sendMessage(userMessage);

      // Reemplaza el indicador de carga con la respuesta real
      setState(() {
        _messages.first = ChatMessage(text: aiResponse, isUser: false);
      });
    } catch (e) {
      // Maneja el error y muéstralo en el chat
      setState(() {
        _messages.first = ChatMessage(
          text: "Lo siento, no pude conectar con la IA. Revisa tu API Key o conexión.",
          isUser: false,
        );
      });
      debugPrint("Error al conectar con IA: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CHATBOT EN FOODMIND'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ListTile(
                  title: Align(
                    alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      decoration: BoxDecoration(
                        color: message.isUser ? Colors.teal[100] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: message.isLoading
                          ? const SizedBox(
                              width: 25,
                              height: 25,
                              child: CircularProgressIndicator(strokeWidth: 3),
                            )
                          : Text(message.text, style: const TextStyle(fontSize: 15)),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Pregúntame algo sobre recetas...',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (value) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: Colors.teal),
                  icon: const Icon(Icons.send_rounded),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}