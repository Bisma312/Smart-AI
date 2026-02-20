import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/markdown_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const ChatScreen({Key? key, required this.toggleTheme}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isButtonEnabled = false; 

  @override
  void initState() {
    super.initState();
    
    _controller.addListener(() {
      setState(() {
        _isButtonEnabled = _controller.text.trim().isNotEmpty;
      });
    });
  }

  void _sendMessage(ChatProvider provider) {
    if (_controller.text.trim().isEmpty) return; 
    provider.sendMessage(_controller.text.trim());
    _controller.clear();
    setState(() => _isButtonEnabled = false); 

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ChatProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "AI Assistant 👩🏻‍💻",
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: "Clear Chat",
            onPressed: () => provider.clearMessages(context),
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: provider.messages.length + (provider.isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (provider.isTyping && index == provider.messages.length) {
                  return const TypingIndicator();
                }
                final msg = provider.messages[index];
                return msg.isUser
                    ? MessageBubble(text: msg.text, isUser: true)
                    : MarkdownMessage(text: msg.text, isUser: false);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _isButtonEnabled
                      ? () => _sendMessage(provider)
                      : null, 
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
