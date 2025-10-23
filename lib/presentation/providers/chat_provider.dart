import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../data/models/conversation.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/product_detail.dart';
import '../../data/repositories/chat_repository.dart';
import 'auth_provider.dart';

// Các enum giữ nguyên
enum ChatConnectionStatus { disconnected, connecting, connected, error }
enum ConversationListStatus { initial, loading, loaded, error }
enum MessageListStatus { initial, loading, loaded, error }
enum SendMessageStatus { initial, sending, sent, error }
enum CreateConversationStatus { initial, loading, success, error }

class ChatProvider with ChangeNotifier {
  final ChatRepository _chatRepository;
  final AuthProvider _authProvider;

  WebSocketChannel? _webSocketChannel;
  ChatConnectionStatus _connectionStatus = ChatConnectionStatus.disconnected;
  String? _webSocketError;

  ConversationListStatus _conversationListStatus = ConversationListStatus.initial;
  List<Conversation> _conversations = [];
  String? _conversationListError;

  MessageListStatus _messageListStatus = MessageListStatus.initial;
  Map<String, List<ChatMessage>> _messagesByConversation = {};
  String? _messageListError;
  String? _activeConversationId;

  SendMessageStatus _sendMessageStatus = SendMessageStatus.initial;
  String? _sendMessageError;

  CreateConversationStatus _createConversationStatus = CreateConversationStatus.initial;
  String? _createConversationError;

  static const String _webSocketIpAddress = "192.168.110.67";
  static const String _webSocketPort = "8086";
  static const String _webSocketPath = "/chat";

  ChatProvider({required ChatRepository chatRepository, required AuthProvider authProvider})
      : _chatRepository = chatRepository,
        _authProvider = authProvider {
    _authProvider.addListener(_handleAuthChange);
    _handleAuthChange();
  }

  // Getters
  ChatConnectionStatus get connectionStatus => _connectionStatus;
  String? get stompError => _webSocketError;
  ConversationListStatus get conversationListStatus => _conversationListStatus;
  List<Conversation> get conversations => List.unmodifiable(_conversations);
  String? get conversationListError => _conversationListError;
  MessageListStatus get messageListStatus => _messageListStatus;
  List<ChatMessage> get activeConversationMessages =>
      _messagesByConversation.containsKey(_activeConversationId)
          ? List.unmodifiable(_messagesByConversation[_activeConversationId]!)
          : [];
  String? get messageListError => _messageListError;
  String? get activeConversationId => _activeConversationId;
  SendMessageStatus get sendMessageStatus => _sendMessageStatus;
  String? get sendMessageError => _sendMessageError;
  CreateConversationStatus get createConversationStatus => _createConversationStatus;
  String? get createConversationError => _createConversationError;

  void _handleAuthChange() {
    print("ChatProvider: _handleAuthChange. Auth isAuthenticated: ${_authProvider.isAuthenticated}, AuthToken: ${_authProvider.authToken != null}");
    if (_authProvider.isAuthenticated && _authProvider.authToken != null) {
      if (_connectionStatus != ChatConnectionStatus.connected && _connectionStatus != ChatConnectionStatus.connecting) {
        connectToChatWebSocket(_authProvider.authToken!);
      }
    } else {
      disconnectFromChatWebSocket();
      clearChatDataOnLogout();
    }
  }

  void authProviderUpdated() {
    print("ChatProvider: authProviderUpdated (called by ProxyProvider), triggering _handleAuthChange.");
    _handleAuthChange();
  }

  void connectToChatWebSocket(String token) {
    if (_webSocketChannel != null) {
      print("ChatProvider: WebSocket đã kết nối.");
      if (_connectionStatus != ChatConnectionStatus.connected) {
        _connectionStatus = ChatConnectionStatus.connected;
        notifyListeners();
      }
      return;
    }
    if (_connectionStatus == ChatConnectionStatus.connecting) {
      print("ChatProvider: WebSocket đang trong quá trình kết nối, vui lòng đợi.");
      return;
    }

    print("ChatProvider: Bắt đầu kết nối tới WebSocket...");
    _connectionStatus = ChatConnectionStatus.connecting;
    _webSocketError = null;
    notifyListeners();

    final String webSocketUrl = 'ws://$_webSocketIpAddress:$_webSocketPort$_webSocketPath';
    print("ChatProvider: Connecting to WebSocket URL: $webSocketUrl");

    try {
      _webSocketChannel = IOWebSocketChannel.connect(
        Uri.parse(webSocketUrl),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      _webSocketChannel!.stream.listen(
            (dynamic message) {
          print("ChatProvider: Nhận được tin nhắn qua WebSocket: $message");
          try {
            final Map<String, dynamic> messageJson = jsonDecode(message);
            final newMessage = ChatMessage.fromJson(messageJson, _authProvider.userProfile?.id ?? '');
            _handleNewMessage(newMessage);
          } catch (e, s) {
            print("ChatProvider: Lỗi parse tin nhắn từ WebSocket: $e");
            print("ChatProvider: Stacktrace: $s");
          }
        },
        onError: (error) {
          print("ChatProvider: Lỗi kết nối WebSocket: $error");
          _connectionStatus = ChatConnectionStatus.error;
          _webSocketError = error.toString();
          _webSocketChannel = null;
          notifyListeners();
        },
        onDone: () {
          print("ChatProvider: WebSocket đã ngắt kết nối.");
          if (_connectionStatus != ChatConnectionStatus.error && _connectionStatus != ChatConnectionStatus.connecting) {
            _connectionStatus = ChatConnectionStatus.disconnected;
          }
          _webSocketChannel = null;
          notifyListeners();
        },
      );

      _connectionStatus = ChatConnectionStatus.connected;
      notifyListeners();
    } catch (e) {
      print("ChatProvider: Lỗi kết nối WebSocket: $e");
      _connectionStatus = ChatConnectionStatus.error;
      _webSocketError = e.toString();
      _webSocketChannel = null;
      notifyListeners();
    }
  }

  void _handleNewMessage(ChatMessage newMessage) {
    final String currentUserId = _authProvider.userProfile?.id ?? '';
    print("ChatProvider: _handleNewMessage for convId: ${newMessage.conversationId}, senderId: ${newMessage.senderId}, currentUserId: $currentUserId, content: '${newMessage.content}'");

    final List<ChatMessage> conversationMessages = List.from(_messagesByConversation[newMessage.conversationId] ?? []);
    final existingMessageIndex = newMessage.id != null ? conversationMessages.indexWhere((m) => m.id == newMessage.id) : -1;

    if (existingMessageIndex != -1) {
      print("ChatProvider: Tin nhắn ${newMessage.id} đã tồn tại, bỏ qua thêm mới.");
    } else {
      conversationMessages.add(newMessage.copyWith(isMe: newMessage.senderId == currentUserId));
    }
    conversationMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    _messagesByConversation[newMessage.conversationId] = conversationMessages;

    final convIndex = _conversations.indexWhere((c) => c.id == newMessage.conversationId);
    if (convIndex != -1) {
      final oldConv = _conversations[convIndex];
      _conversations[convIndex] = oldConv.copyWith(
        lastMessageContent: newMessage.content,
        lastMessageTimestamp: newMessage.timestamp,
        unreadCount: (newMessage.senderId != currentUserId && _activeConversationId != newMessage.conversationId)
            ? (oldConv.unreadCount + 1)
            : (_activeConversationId == newMessage.conversationId ? 0 : oldConv.unreadCount),
      );
      _conversations.sort((a, b) => (b.lastMessageTimestamp ?? DateTime(1970)).compareTo(a.lastMessageTimestamp ?? DateTime(1970)));
    } else {
      print("ChatProvider: Nhận tin nhắn cho cuộc trò chuyện mới (${newMessage.conversationId}) mà chưa có trong danh sách. Đang tải lại danh sách cuộc trò chuyện.");
      fetchUserConversations();
    }
    notifyListeners();
  }

  void disconnectFromChatWebSocket() {
    print("ChatProvider: disconnectFromChatWebSocket called.");
    if (_webSocketChannel != null) {
      print("ChatProvider: Đang ngắt kết nối WebSocket thực sự...");
      _webSocketChannel!.sink.close();
      _webSocketChannel = null;
    } else {
      print("ChatProvider: WebSocket không connected hoặc null, không cần ngắt kết nối.");
    }

    if (_connectionStatus != ChatConnectionStatus.error && _connectionStatus != ChatConnectionStatus.connecting) {
      _connectionStatus = ChatConnectionStatus.disconnected;
    }
    notifyListeners();
  }

  Future<void> fetchUserConversations() async {
    if (!_authProvider.isAuthenticated || _authProvider.authToken == null || _authProvider.userProfile?.id == null) {
      _conversationListError = "Người dùng chưa đăng nhập.";
      _conversationListStatus = ConversationListStatus.error;
      if (_conversations.isNotEmpty) _conversations = [];
      notifyListeners();
      return;
    }
    _conversationListStatus = ConversationListStatus.loading;
    _conversationListError = null;
    notifyListeners();
    try {
      _conversations = await _chatRepository.getUserConversations(_authProvider.authToken!, _authProvider.userProfile!.id!);
      _conversations.sort((a, b) => (b.lastMessageTimestamp ?? DateTime(1970)).compareTo(a.lastMessageTimestamp ?? DateTime(1970)));
      _conversationListStatus = ConversationListStatus.loaded;
    } catch (e) {
      _conversationListError = e.toString();
      _conversationListStatus = ConversationListStatus.error;
      _conversations = [];
    }
    notifyListeners();
  }

  Future<void> fetchMessagesForConversation(String conversationId, {bool loadMore = false}) async {
    final String currentUserId = _authProvider.userProfile?.id ?? '';
    if (!_authProvider.isAuthenticated || _authProvider.authToken == null || currentUserId.isEmpty) {
      _messageListError = "Người dùng chưa đăng nhập để tải tin nhắn.";
      _messageListStatus = MessageListStatus.error;
      if (_messagesByConversation[conversationId]?.isNotEmpty ?? false) {
        _messagesByConversation[conversationId] = [];
      }
      notifyListeners();
      return;
    }

    if (_messageListStatus == MessageListStatus.loading && !loadMore) return;

    _messageListStatus = MessageListStatus.loading;
    _messageListError = null;
    if (!loadMore) {
      _messagesByConversation[conversationId] = [];
    }
    _activeConversationId = conversationId;
    notifyListeners();

    try {
      final fetchedMessages = await _chatRepository.getConversationMessages(_authProvider.authToken!, conversationId, currentUserId);
      if (loadMore) {
        // TODO: Implement logic load more
      } else {
        _messagesByConversation[conversationId] = fetchedMessages;
      }
      _messagesByConversation[conversationId]?.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      _messageListStatus = MessageListStatus.loaded;

      if (_activeConversationId == conversationId) {
        final convIndex = _conversations.indexWhere((c) => c.id == conversationId);
        if (convIndex != -1 && _conversations[convIndex].unreadCount > 0) {
          _conversations[convIndex] = _conversations[convIndex].copyWith(unreadCount: 0);
        }
      }
    } catch (e) {
      _messageListError = e.toString();
      _messageListStatus = MessageListStatus.error;
    }
    notifyListeners();
  }

  Future<ChatMessage?> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    final String currentUserId = _authProvider.userProfile?.id ?? '';
    if (!_authProvider.isAuthenticated || _authProvider.authToken == null || currentUserId.isEmpty) {
      _sendMessageError = "Người dùng chưa đăng nhập để gửi tin nhắn.";
      _sendMessageStatus = SendMessageStatus.error;
      notifyListeners();
      return null;
    }
    if (content.trim().isEmpty) {
      _sendMessageError = "Nội dung tin nhắn không được rỗng.";
      _sendMessageStatus = SendMessageStatus.error;
      notifyListeners();
      return null;
    }

    _sendMessageStatus = SendMessageStatus.sending;
    _sendMessageError = null;

    final tempMessageId = 'temp_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecondsSinceEpoch}';
    final optimisticMessage = ChatMessage(
      id: tempMessageId,
      conversationId: conversationId,
      senderId: currentUserId,
      content: content.trim(),
      timestamp: DateTime.now(),
      isMe: true,
      status: MessageStatus.sending,
    );

    final currentMessages = List<ChatMessage>.from(_messagesByConversation[conversationId] ?? []);
    currentMessages.add(optimisticMessage);
    _messagesByConversation[conversationId] = currentMessages;

    final convIndexOptimistic = _conversations.indexWhere((c) => c.id == conversationId);
    if (convIndexOptimistic != -1) {
      _conversations[convIndexOptimistic] = _conversations[convIndexOptimistic].copyWith(
        lastMessageContent: optimisticMessage.content,
        lastMessageTimestamp: optimisticMessage.timestamp,
        unreadCount: 0,
      );
      _conversations.sort((a, b) => (b.lastMessageTimestamp ?? DateTime(1970)).compareTo(a.lastMessageTimestamp ?? DateTime(1970)));
    }
    notifyListeners();

    try {
      final sentMessageByAPI = await _chatRepository.sendMessage(
        _authProvider.authToken!,
        conversationId,
        currentUserId,
        content.trim(),
        currentUserId,
      );

      final messageIndex = _messagesByConversation[conversationId]?.indexWhere((m) => m.id == tempMessageId) ?? -1;
      if (messageIndex != -1) {
        _messagesByConversation[conversationId]![messageIndex] = sentMessageByAPI.copyWith(status: MessageStatus.sent, isMe: true);
      } else {
        _messagesByConversation[conversationId]?.add(sentMessageByAPI.copyWith(status: MessageStatus.sent, isMe: true));
      }
      _messagesByConversation[conversationId]?.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      final convIndexServer = _conversations.indexWhere((c) => c.id == conversationId);
      if (convIndexServer != -1) {
        _conversations[convIndexServer] = _conversations[convIndexServer].copyWith(
          lastMessageContent: sentMessageByAPI.content,
          lastMessageTimestamp: sentMessageByAPI.timestamp,
        );
        _conversations.sort((a, b) => (b.lastMessageTimestamp ?? DateTime(1970)).compareTo(a.lastMessageTimestamp ?? DateTime(1970)));
      }
      _sendMessageStatus = SendMessageStatus.sent;
      notifyListeners();
      return sentMessageByAPI;
    } catch (e) {
      print("ChatProvider: Lỗi khi gửi tin nhắn qua API: $e");
      _sendMessageError = e.toString();
      _sendMessageStatus = SendMessageStatus.error;

      final messageIndex = _messagesByConversation[conversationId]?.indexWhere((m) => m.id == tempMessageId) ?? -1;
      if (messageIndex != -1) {
        _messagesByConversation[conversationId]![messageIndex] = optimisticMessage.copyWith(status: MessageStatus.failed);
      }
      notifyListeners();
      return null;
    }
  }

  Future<Conversation?> createOrGetConversationWithSeller(String sellerId, {String? buyerId, BuildContext? context}) async {
    final String currentUserId = _authProvider.userProfile?.id ?? '';
    final String effectiveBuyerId = buyerId ?? currentUserId; // Sử dụng buyerId nếu có, nếu không thì dùng currentUserId

    print("ChatProvider: createOrGetConversationWithSeller - sellerId: $sellerId, buyerId: $effectiveBuyerId");

    if (!_authProvider.isAuthenticated || _authProvider.authToken == null || effectiveBuyerId.isEmpty) {
      _createConversationError = "Vui lòng đăng nhập để bắt đầu trò chuyện.";
      _createConversationStatus = CreateConversationStatus.error;
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Vui lòng đăng nhập để bắt đầu trò chuyện.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      notifyListeners();
      return null;
    }
    if (sellerId == effectiveBuyerId) {
      _createConversationError = "Bạn không thể tự trò chuyện với chính mình.";
      _createConversationStatus = CreateConversationStatus.error;
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Bạn không thể tự trò chuyện với chính mình.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      notifyListeners();
      return null;
    }

    // Kiểm tra cuộc trò chuyện hiện có
    final existing = _conversations.where((c) => c.participantIds.contains(effectiveBuyerId) && c.participantIds.contains(sellerId));
    if (existing.isNotEmpty) {
      print("ChatProvider: Đã tìm thấy cuộc trò chuyện với seller $sellerId, ID: ${existing.first.id}");
      _createConversationStatus = CreateConversationStatus.success;
      notifyListeners();
      return existing.first;
    }

    _createConversationStatus = CreateConversationStatus.loading;
    _createConversationError = null;
    notifyListeners();

    try {
      final newConversation = await _chatRepository.createOrGetConversation(
        _authProvider.authToken!,
        effectiveBuyerId,
        sellerId,
        currentUserId, // Người gửi yêu cầu, thường là userId hiện tại
      );
      if (newConversation != null && !_conversations.any((c) => c.id == newConversation.id)) {
        _conversations.insert(0, newConversation);
        _conversations.sort((a, b) => (b.lastMessageTimestamp ?? DateTime(1970)).compareTo(a.lastMessageTimestamp ?? DateTime(1970)));
        // Tự động tải tin nhắn sau khi tạo cuộc trò chuyện
        fetchMessagesForConversation(newConversation.id);
      }
      _createConversationStatus = CreateConversationStatus.success;
      notifyListeners();
      return newConversation;
    } catch (e) {
      print("ChatProvider: Lỗi khi tạo/lấy cuộc trò chuyện với seller: $e");
      _createConversationError = "Không tìm thấy người bán hoặc lỗi tạo cuộc trò chuyện: $e";
      _createConversationStatus = CreateConversationStatus.error;
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không tìm thấy người bán hoặc lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      notifyListeners();
      return null;
    }
  }

  void setActiveConversation(String? conversationId) {
    print("ChatProvider: Setting active conversation to: $conversationId");
    _activeConversationId = conversationId;
    if (conversationId != null) {
      final convIndex = _conversations.indexWhere((c) => c.id == conversationId);
      if (convIndex != -1 && _conversations[convIndex].unreadCount > 0) {
        _conversations[convIndex] = _conversations[convIndex].copyWith(unreadCount: 0);
      }
      if (_messagesByConversation[conversationId] == null || _messagesByConversation[conversationId]!.isEmpty) {
        fetchMessagesForConversation(conversationId);
      }
    }
    notifyListeners();
  }

  void clearChatDataOnLogout() {
    _conversations = [];
    _messagesByConversation = {};
    _activeConversationId = null;
    _conversationListStatus = ConversationListStatus.initial;
    _messageListStatus = MessageListStatus.initial;
    _sendMessageStatus = SendMessageStatus.initial;
    _createConversationStatus = CreateConversationStatus.initial;
    _conversationListError = null;
    _messageListError = null;
    _sendMessageError = null;
    _createConversationError = null;
    print("ChatProvider: Dữ liệu chat đã được xóa do đăng xuất.");
    notifyListeners();
  }

  @override
  void dispose() {
    print("ChatProvider disposed.");
    _authProvider.removeListener(_handleAuthChange);
    disconnectFromChatWebSocket();
    super.dispose();
  }
}

// Các extension copyWith (giữ nguyên)
extension ChatMessageCopy on ChatMessage {
  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? receiverId,
    String? content,
    DateTime? timestamp,
    bool? isRead,
    MessageStatus? status,
    bool? isMe,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      isMe: isMe ?? this.isMe,
    );
  }
}

extension ConversationCopy on Conversation {
  Conversation copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    String? lastMessageContent,
    DateTime? lastMessageTimestamp,
    int? unreadCount,
    List<String>? participantIds,
    List<UserProfileShort>? participantsInfo,
  }) {
    return Conversation(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      lastMessageContent: lastMessageContent ?? this.lastMessageContent,
      lastMessageTimestamp: lastMessageTimestamp ?? this.lastMessageTimestamp,
      unreadCount: unreadCount ?? this.unreadCount,
      participantIds: participantIds ?? this.participantIds,
      participantsInfo: participantsInfo ?? this.participantsInfo,
    );
  }
}