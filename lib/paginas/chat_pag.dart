import 'package:flutter/material.dart';
import 'package:foodmind_integrador/config/openai_service.dart';
import 'app_localizations.dart'; 

class ChatMessage {
  final String text;
  final bool isUser;
  final bool isLoading;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.isLoading = false,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [];
  late final OpenAIService _aiService;
  late AnimationController _animationController;
  late Animation<double> _bounceAnimation;
  
  bool _isTyping = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _aiService = OpenAIService();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _bounceAnimation = Tween<double>(begin: 0.0, end: 0.15).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _messages.add(ChatMessage(
      text: 'Cargando saludo...', 
      isUser: false,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messages.isNotEmpty && _messages.first.text == 'Cargando saludo...') {
      _updateWelcomeMessage();
    }
  }

  // 🔥 CORRECCIÓN CRÍTICA AQUÍ
  @override
  void dispose() {
    // Primero detenemos y eliminamos el controlador de animación
    _animationController.stop();
    _animationController.dispose();
    
    // Luego eliminamos los controladores de texto y scroll
    _controller.dispose();
    _scrollController.dispose();
    
    // Al final llamamos al super
    super.dispose();
  }

  void _updateWelcomeMessage() {
    final hour = DateTime.now().hour;
    String greeting;
    
    if (hour >= 5 && hour < 12) {
      greeting = AppLocalizations.of(context).translate('good_morning');
    } else if (hour >= 12 && hour < 19) {
      greeting = AppLocalizations.of(context).translate('good_afternoon');
    } else {
      greeting = AppLocalizations.of(context).translate('good_evening');
    }

    setState(() {
      _messages[0] = ChatMessage(
        text: '$greeting!\n\n${AppLocalizations.of(context).translate('ai_intro')}\n\n'
              '${AppLocalizations.of(context).translate('ai_help_1')}\n'
              '• ${AppLocalizations.of(context).translate('ai_help_2')}\n'
              '• ${AppLocalizations.of(context).translate('ai_help_3')}\n'
              '• ${AppLocalizations.of(context).translate('ai_help_4')}\n\n'
              '${AppLocalizations.of(context).translate('ai_help_5')}',
        isUser: false,
      );
    });
  }

  Future<void> _sendMessage() async {
    if (_controller.text.isEmpty || _isTyping) return;

    final userMessage = _controller.text;
    _controller.clear();

    setState(() {
      _messages.add(ChatMessage(text: userMessage, isUser: true));
      _isTyping = true;
      _messages.add(ChatMessage(text: '', isUser: false, isLoading: true));
    });

    _scrollToBottom();

    try {
      final aiResponse = await _aiService.sendMessage(userMessage);

      setState(() {
        _messages.removeLast();
        _messages.add(ChatMessage(text: aiResponse, isUser: false));
        _isTyping = false;
      });
    } catch (e) {
      setState(() {
        _messages.removeLast();
        _messages.add(ChatMessage(
          text: AppLocalizations.of(context).translate('ai_error'),
          isUser: false,
        ));
        _isTyping = false;
      });
      debugPrint("Error al conectar con IA: $e");
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, -10 * _bounceAnimation.value),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.teal.shade400,
                        Colors.teal.shade700,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.smart_toy_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).translate('ai_title'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isTyping 
                      ? AppLocalizations.of(context).translate('typing')
                      : AppLocalizations.of(context).translate('connected'),
                    style: TextStyle(
                      fontSize: 11,
                      color: _isTyping ? Colors.teal : Colors.grey.shade600,
                      fontWeight: _isTyping ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.delete_outline_rounded, color: Colors.grey.shade600),
          onPressed: _clearChat,
          tooltip: AppLocalizations.of(context).translate('clear_chat'),
        ),
        IconButton(
          icon: Icon(Icons.refresh_rounded, color: Colors.grey.shade600),
          onPressed: _resetChat,
          tooltip: AppLocalizations.of(context).translate('reset_chat'),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    if (message.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.teal.shade50,
              ),
              child: const Center(
                child: Icon(
                  Icons.smart_toy_rounded,
                  color: Colors.teal,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const SizedBox(
                width: 25,
                height: 25,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.teal,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isUser = message.isUser;
    final time = _formatTime(message.timestamp);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.teal.shade400,
                    Colors.teal.shade700,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.smart_toy_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? Colors.teal.shade700 : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isUser ? 16 : 4),
                  topRight: Radius.circular(isUser ? 4 : 16),
                  bottomLeft: const Radius.circular(16),
                  bottomRight: const Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 15,
                      color: isUser ? Colors.white : Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 10,
                      color: isUser ? Colors.white.withOpacity(0.7) : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 10),
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade200,
              ),
              child: const Center(
                child: Icon(
                  Icons.person_rounded,
                  color: Colors.grey,
                  size: 20,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: IconButton(
                icon: Icon(Icons.attach_file_rounded, color: Colors.grey.shade600),
                onPressed: () {
                  // Funcionalidad para adjuntar archivos
                },
                tooltip: AppLocalizations.of(context).translate('attach_file'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: FocusNode(),
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).translate('chat_hint'),
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.teal.shade500,
                    Colors.teal.shade700,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: _sendMessage,
                tooltip: AppLocalizations.of(context).translate('send_message'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.red.shade400),
            const SizedBox(width: 8),
            Text(AppLocalizations.of(context).translate('clear_chat')),
          ],
        ),
        content: Text(AppLocalizations.of(context).translate('clear_chat_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).translate('cancel')),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _messages.clear();
                _updateWelcomeMessage();
              });
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context).translate('clear'), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _resetChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.refresh_rounded, color: Colors.teal.shade700),
            const SizedBox(width: 8),
            Text(AppLocalizations.of(context).translate('reset_chat')),
          ],
        ),
        content: Text(AppLocalizations.of(context).translate('reset_chat_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).translate('cancel')),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _messages.clear();
                _updateWelcomeMessage();
              });
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context).translate('reset'), style: const TextStyle(color: Colors.teal)),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return AppLocalizations.of(context).translate('now');
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }
}