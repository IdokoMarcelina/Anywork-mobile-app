import 'package:anywork_frontend/core/network/api_endpoints.dart';
import 'package:anywork_frontend/core/services/auth_storage.dart';
import 'package:anywork_frontend/core/services/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();
  io.Socket? _socket;

  List<Map<String, dynamic>> _conversations = [];
  List<Map<String, dynamic>> _messages = [];
  bool _isLoadingConversations = false;
  bool _isLoadingMessages = false;
  bool _isSending = false;
  int _unreadCount = 0;
  String? _currentConversationId;
  String? _myUserId;
  final List<Map<String, dynamic>> _messageQueue = [];

  List<Map<String, dynamic>> get conversations => _conversations;
  List<Map<String, dynamic>> get messages => _messages;
  bool get isLoadingConversations => _isLoadingConversations;
  bool get isLoadingMessages => _isLoadingMessages;
  bool get isSending => _isSending;
  int get unreadCount => _unreadCount;

  /// Helper to extract a conversation ID string from the 'conversation' field
  /// which may be a plain String or a populated Map.
  String? _extractConversationId(dynamic field) {
    if (field is String) return field;
    if (field is Map) return (field['_id'] ?? field['id'])?.toString();
    return field?.toString();
  }

  /// 🔌 Initialize Socket Connection
  Future<void> initSocket() async {
    final token = await AuthStorage.getToken();
    _myUserId = await AuthStorage.getUserId();
    if (token == null) return;

    _socket = io.io(
      ApiEndpoints.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('🔌 Socket connected');
      _sendQueuedMessages();
    });

    _socket!.on('new_message', _handleNewMessage);

    _socket!.on('message_notification', (data) {
      _unreadCount++;
      notifyListeners();
      fetchConversations();
    });

    _socket!.on('error', (data) {
      debugPrint('🔌 Server error: $data');
    });

    _socket!.onConnectError((data) {
      debugPrint('🔌 Socket connect error: $data');
    });

    _socket!.onError((data) {
      debugPrint('🔌 Socket error: $data');
    });

    _socket!.onDisconnect((_) => debugPrint('🔌 Socket disconnected'));
  }

  /// Handle incoming socket messages — deduplicate against optimistic sends
  void _handleNewMessage(dynamic data) {
    if (data is! Map) return;
    final message = Map<String, dynamic>.from(data);
    final msgConvId = _extractConversationId(message['conversation']);

    if (msgConvId == _currentConversationId) {
      // Check if we already added this message optimistically
      final msgId = (message['_id'] ?? message['id'])?.toString();
      final alreadyExists = msgId != null &&
          _messages.any((m) => (m['_id'] ?? m['id'])?.toString() == msgId);

      if (!alreadyExists) {
        // Also check if this is a duplicate of our optimistic message
        // by matching sender + text + recent timestamp
        final isDuplicate = _messages.any((m) =>
            m['_optimistic'] == true &&
            m['text'] == message['text']);

        if (isDuplicate) {
          // Replace the optimistic message with the real one
          final idx = _messages.indexWhere((m) =>
              m['_optimistic'] == true &&
              m['text'] == message['text']);
          if (idx != -1) {
            _messages[idx] = message;
          }
        } else {
          _messages.add(message);
        }
        notifyListeners();
      }
    }
    fetchConversations();
  }

  /// 💬 Conversations
  Future<void> fetchConversations() async {
    _isLoadingConversations = true;
    notifyListeners();

    try {
      final res = await _chatService.getConversations();
      final raw = res['conversations'];
      if (raw is List) {
        _conversations = raw
            .map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{})
            .where((m) => m.isNotEmpty)
            .toList();
      } else {
        _conversations = [];
      }
    } catch (e) {
      debugPrint("fetchConversations error: $e");
    } finally {
      _isLoadingConversations = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> startConversation(String userId) async {
    try {
      final res = await _chatService.getOrCreateConversation(userId);
      return res['conversation'];
    } catch (e) {
      debugPrint("startConversation error: $e");
      return null;
    }
  }

  /// ✉️ Messages
  Future<void> fetchMessages(String conversationId) async {
    _currentConversationId = conversationId;
    _isLoadingMessages = true;
    _messages = [];
    notifyListeners();

    try {
      _socket?.emit('join_conversation', conversationId);

      final res = await _chatService.getMessages(conversationId);
      final raw = res['messages'];
      if (raw is List) {
        _messages = raw
            .map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{})
            .where((m) => m.isNotEmpty)
            .toList();
      } else {
        _messages = [];
      }
    } catch (e) {
      debugPrint("fetchMessages error: $e");
    } finally {
      _isLoadingMessages = false;
      notifyListeners();
    }
  }

  void leaveConversation() {
    if (_currentConversationId != null) {
      _socket?.emit('leave_conversation', _currentConversationId);
      _currentConversationId = null;
      _messages = [];
    }
  }

  /// Send a message via REST (persists to DB) + socket for real-time delivery
  Future<void> sendMessage(String text, {String? imageBase64}) async {
    if (_currentConversationId == null) return;

    _isSending = true;
    notifyListeners();

    try {
      final res = await _chatService.sendMessageRest(
        _currentConversationId!,
        text: text,
        imageBase64: imageBase64,
      );

      final saved = res['message'];
      if (saved is Map<String, dynamic>) {
        final msgId = saved['_id']?.toString();
        final alreadyExists = msgId != null &&
            _messages.any((m) => (m['_id'] ?? m['id'])?.toString() == msgId);
        if (!alreadyExists) {
          final existingIdx = _messages.indexWhere((m) =>
              m['_optimistic'] == true && m['text'] == text);
          if (existingIdx != -1) {
            _messages[existingIdx] = saved;
          } else {
            _messages.add(saved);
          }
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("sendMessage error: $e");
      // Remove optimistic message if it was added
      _messages.removeWhere(
          (m) => m['_optimistic'] == true && m['text'] == text);
      notifyListeners();
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  /// Send queued messages when socket reconnects
  void _sendQueuedMessages() {
    if (_messageQueue.isEmpty) return;
    final queue = List<Map<String, dynamic>>.from(_messageQueue);
    _messageQueue.clear();
    for (final msg in queue) {
      _socket?.emit('send_message', msg);
    }
  }

  Future<void> fetchUnreadCount() async {
    try {
      final res = await _chatService.getUnreadCount();
      _unreadCount = res['unreadCount'] ?? 0;
      notifyListeners();
    } catch (e) {
      debugPrint("fetchUnreadCount error: $e");
    }
  }

  @override
  void dispose() {
    _socket?.disconnect();
    super.dispose();
  }
}
