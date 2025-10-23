// File: lib/presentation/screens/chat_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/auth_provider.dart';
import '../../data/models/conversation.dart';
import 'chat_detail_screen.dart'; // Sẽ tạo màn hình này

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConversations();
    });
  }

  Future<void> _loadConversations({bool isRefresh = false}) async {
    if (!mounted) return;
    final chatProvider = context.read<ChatProvider>();
    // fetchUserConversations đã kiểm tra auth bên trong provider
    await chatProvider.fetchUserConversations();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final authProvider = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tin Nhắn'),
        actions: [
          // Nút tạo cuộc trò chuyện mới (ví dụ)
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: 'Tạo cuộc trò chuyện mới',
            onPressed: () {
              // TODO: Implement UI để chọn người dùng và tạo cuộc trò chuyện
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chức năng tạo cuộc trò chuyện mới chưa được triển khai.')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
            onPressed: () => _loadConversations(isRefresh: true),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (!authProvider.isAuthenticated) {
            return const Center(child: Text('Vui lòng đăng nhập để xem tin nhắn.'));
          }
          if (chatProvider.connectionStatus == ChatConnectionStatus.connecting) {
            return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(height: 10), Text("Đang kết nối server chat...")]));
          }
          if (chatProvider.connectionStatus == ChatConnectionStatus.error) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text("Lỗi kết nối server chat: ${chatProvider.stompError ?? ''}"), ElevatedButton(onPressed: (){ if(authProvider.authToken != null) chatProvider.connectToChatWebSocket(authProvider.authToken!);}, child: Text("Thử lại"))]));
          }


          switch (chatProvider.conversationListStatus) {
            case ConversationListStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case ConversationListStatus.error:
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Lỗi: ${chatProvider.conversationListError ?? "Không thể tải danh sách trò chuyện."}'),
                    ElevatedButton(onPressed: () => _loadConversations(isRefresh: true), child: const Text('Thử lại')),
                  ],
                ),
              );
            case ConversationListStatus.loaded:
              if (chatProvider.conversations.isEmpty) {
                return const Center(child: Text('Không có cuộc trò chuyện nào.'));
              }
              return ListView.separated(
                itemCount: chatProvider.conversations.length,
                itemBuilder: (ctx, index) {
                  final conversation = chatProvider.conversations[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: conversation.avatarUrl != null && conversation.avatarUrl!.isNotEmpty
                          ? NetworkImage(conversation.avatarUrl!)
                          : null,
                      child: conversation.avatarUrl == null || conversation.avatarUrl!.isEmpty
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(conversation.name, style: TextStyle(fontWeight: conversation.unreadCount > 0 ? FontWeight.bold : FontWeight.normal)),
                    subtitle: Text(
                        conversation.lastMessageContent ?? 'Chưa có tin nhắn',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: conversation.unreadCount > 0 ? FontWeight.bold : FontWeight.normal, color: conversation.unreadCount > 0 ? theme.colorScheme.primary : null)
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(conversation.formattedLastTimestamp, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                        if (conversation.unreadCount > 0) ...[
                          const SizedBox(height: 4),
                          Badge(
                            label: Text(conversation.unreadCount.toString()),
                            backgroundColor: theme.colorScheme.error,
                          ),
                        ]
                      ],
                    ),
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ChatDetailScreen(conversation: conversation),
                      ));
                    },
                  );
                },
                separatorBuilder: (ctx, index) => const Divider(height: 1, indent: 70),
              );
            case ConversationListStatus.initial:
            default:
              return const Center(child: Text('Đang tải danh sách trò chuyện...'));
          }
        },
      ),
    );
  }
}
