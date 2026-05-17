import 'package:anywork_frontend/core/providers/auth_provider.dart';
import 'package:anywork_frontend/core/providers/chat_provider.dart';
import 'package:anywork_frontend/utilities/colors.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, this.recipient});

  final Map<String, dynamic>? recipient;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _conversationId;
  Map<String, dynamic>? _recipient;

  @override
  void initState() {
    super.initState();

    // The `extra` data can arrive in several shapes:
    //  1. {'conversationId': '...', 'recipient': {user map}}  — from chat list
    //  2. {'recipient': {user map}}                           — from task details (no existing conv)
    //  3. {user map with _id, name, ...}                      — direct user map
    final data = widget.recipient;
    if (data != null && data.containsKey('conversationId')) {
      _conversationId = data['conversationId']?.toString();
      final r = data['recipient'];
      if (r is Map) {
        _recipient = Map<String, dynamic>.from(r);
      } else if (r is String) {
        _recipient = {'_id': r, 'name': 'User', 'avatar': null};
      }
    } else if (data != null && data.containsKey('recipient')) {
      // Wrapped recipient without conversationId — from task details / task cards
      final r = data['recipient'];
      if (r is Map) {
        _recipient = Map<String, dynamic>.from(r);
      } else if (r is String) {
        _recipient = {'_id': r, 'name': 'User', 'avatar': null};
      }
    } else if (data != null && (data.containsKey('_id') || data.containsKey('id'))) {
      // Direct user map
      _recipient = data;
    } else if (data != null) {
      // Fallback
      _recipient = data;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final chatProvider = context.read<ChatProvider>();
      
      if (_conversationId == null && _recipient != null) {
        final userId = (_recipient!['_id'] ?? _recipient!['id']).toString();
        final conv = await chatProvider.startConversation(userId);
        if (conv != null) {
          _conversationId = conv['_id'];
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to start conversation. Please try again.')),
          );
        }
      }

      if (_conversationId != null) {
        chatProvider.fetchMessages(_conversationId!);
      }

      // Add listener for scrolling
      chatProvider.addListener(_onChatUpdate);
    });
  }

  void _onChatUpdate() {
    if (mounted) {
      _scrollToBottom();
    }
  }

  @override
  void dispose() {
    context.read<ChatProvider>().removeListener(_onChatUpdate);
    context.read<ChatProvider>().leaveConversation();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final myId = context.read<AuthProvider>().userId;
    final String name = _recipient?['name'] ?? "Chat";
    final String? avatar = _recipient?['avatar'];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leadingWidth: 200,
        leading: Row(
          children: [
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            CircleAvatar(
              radius: 18,
              backgroundImage: avatar != null ? NetworkImage(avatar) : null,
              child: avatar == null ? Text(name[0].toUpperCase()) : null,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: chatProvider.isLoadingMessages
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      itemCount: chatProvider.messages.length,
                      itemBuilder: (context, index) {
                        final msg = chatProvider.messages[index];
                        final bool isMe = (msg['sender'] is Map 
                            ? (msg['sender']['_id'] ?? msg['sender']['id']) 
                            : msg['sender']).toString() == myId;

                        return _chatBubble(
                          message: msg['text'] ?? "",
                          isSentByMe: isMe,
                          time: "", // Add proper formatting if needed
                        );
                      },
                    ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        fillColor: const Color(0xFFF0F0F0),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () async {
                        if (_messageController.text.trim().isNotEmpty) {
                          if (_conversationId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Could not send message. No active conversation.')),
                            );
                            return;
                          }
                          await chatProvider.sendMessage(_messageController.text.trim());
                          _messageController.clear();
                          _scrollToBottom();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chatBubble({
    required String message,
    required bool isSentByMe,
    required String time,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        top: 10,
        left: isSentByMe ? 50 : 0,
        right: isSentByMe ? 0 : 50,
      ),
      child: Column(
        crossAxisAlignment: isSentByMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSentByMe ? AppColors.primary : Colors.grey[300],
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isSentByMe ? 16 : 0),
                bottomRight: Radius.circular(isSentByMe ? 0 : 16),
              ),
            ),
            child: Text(
              message,
              style: TextStyle(
                color: isSentByMe ? Colors.white : Colors.black87,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}

