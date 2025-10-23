import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final activeMessages = chatProvider.activeConversationMessages;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trò chuyện'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: activeMessages.length,
              itemBuilder: (context, index) {
                final message = activeMessages[index];
                return ListTile(
                  title: Text(message.content),
                  subtitle: Text(message.timestamp.toString()),
                  trailing: message.isMe
                      ? const Icon(Icons.person, color: Colors.blue)
                      : const Icon(Icons.person_outline, color: Colors.grey),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Nhập tin nhắn...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty && chatProvider.activeConversationId != null) {
                        chatProvider.sendMessage(
                          conversationId: chatProvider.activeConversationId!,
                          content: value.trim(),
                        );
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    // Logic gửi tin nhắn (có thể thêm TextEditingController để quản lý input)
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}