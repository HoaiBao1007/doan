// File: lib/presentation/screens/chat_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/conversation.dart';
import '../../data/models/chat_message.dart';
import '../providers/chat_provider.dart';
import '../providers/auth_provider.dart';

class ChatDetailScreen extends StatefulWidget {
  final Conversation conversation;

  const ChatDetailScreen({super.key, required this.conversation});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.setActiveConversation(widget.conversation.id);
    // Tải tin nhắn khi màn hình được mở
    // fetchMessagesForConversation đã được gọi trong setActiveConversation nếu list rỗng
    // Hoặc bạn có thể gọi rõ ràng ở đây nếu muốn refresh mỗi lần vào
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (mounted) {
    //      chatProvider.fetchMessagesForConversation(widget.conversation.id);
    //   }
    // });

    // Tự động cuộn xuống cuối khi có tin nhắn mới hoặc khi bàn phím hiện lên
    chatProvider.addListener(_scrollToBottomListener);
  }

  void _scrollToBottomListener() {
    if (!mounted) return;
    // Đợi một chút để UI cập nhật rồi mới cuộn
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }


  @override
  void dispose() {
    Provider.of<ChatProvider>(context, listen: false).removeListener(_scrollToBottomListener);
    Provider.of<ChatProvider>(context, listen: false).setActiveConversation(null); // Xóa active conversation
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final chatProvider = context.read<ChatProvider>();
    chatProvider.sendMessage(
      conversationId: widget.conversation.id,
      content: content,
    );
    _messageController.clear();
    // _scrollToBottom(); // Gọi sau khi tin nhắn được thêm vào UI (Provider sẽ notify)
  }


  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final authUserId = context.watch<AuthProvider>().userProfile?.id;
    final messages = chatProvider.activeConversationMessages;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: widget.conversation.avatarUrl != null && widget.conversation.avatarUrl!.isNotEmpty
                  ? NetworkImage(widget.conversation.avatarUrl!)
                  : null,
              child: widget.conversation.avatarUrl == null || widget.conversation.avatarUrl!.isEmpty
                  ? const Icon(Icons.person, size: 20)
                  : null,
            ),
            const SizedBox(width: 10),
            Text(widget.conversation.name),
          ],
        ),
        // actions: [
        //   IconButton(icon: Icon(Icons.more_vert), onPressed: (){
        //     // TODO: Options for conversation
        //   })
        // ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chatProvider.messageListStatus == MessageListStatus.loading && messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : messages.isEmpty && chatProvider.messageListStatus == MessageListStatus.loaded
                ? const Center(child: Text('Chưa có tin nhắn nào.\nHãy bắt đầu cuộc trò chuyện!'))
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              itemCount: messages.length,
              itemBuilder: (ctx, index) {
                final message = messages[index];
                final bool isMe = message.senderId == authUserId;
                return _buildMessageBubble(message, isMe, theme);
              },
            ),
          ),
          if (chatProvider.messageListStatus == MessageListStatus.error)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('Lỗi tải tin nhắn: ${chatProvider.messageListError}', style: const TextStyle(color: Colors.red)),
            ),
          _buildMessageInputField(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isMe, ThemeData theme) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(
            color: isMe ? theme.colorScheme.primary : theme.colorScheme.surfaceVariant,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(0),
              bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 1),
              )
            ]
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(color: isMe ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant, fontSize: 15),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.formattedTimestamp,
                  style: TextStyle(fontSize: 10, color: (isMe ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant).withOpacity(0.7)),
                ),
                if(isMe) ...[
                  const SizedBox(width: 5),
                  Icon(
                    message.status == MessageStatus.sending ? Icons.access_time_filled_rounded :
                    message.status == MessageStatus.sent ? Icons.done_rounded :
                    message.status == MessageStatus.delivered ? Icons.done_all_rounded : // Giả sử có delivered
                    message.status == MessageStatus.read ? Icons.done_all_rounded : // Giả sử read cũng là done_all
                    Icons.error_outline_rounded, // Cho failed
                    size: 12,
                    color: message.status == MessageStatus.read ? Colors.blueAccent : (isMe ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant).withOpacity(0.7),
                  )
                ]
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInputField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -1),
            blurRadius: 4,
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: SafeArea( // Để tránh bị che bởi notch hoặc bottom system UI
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.add_photo_alternate_outlined, color: Theme.of(context).colorScheme.primary),
              onPressed: () {
                // TODO: Implement image picker
              },
            ),
            Expanded(
              child: TextField(
                controller: _messageController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Nhập tin nhắn...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(Icons.send_rounded, color: Theme.of(context).colorScheme.primary),
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
