import 'package:anywork_frontend/core/providers/auth_provider.dart';
import 'package:anywork_frontend/core/providers/chat_provider.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().fetchConversations();
    });
  }

  /// Normalize a participant entry which may be a populated Map or a raw String ID.
  Map<String, dynamic> _normalizeParticipant(dynamic p) {
    if (p is Map) return Map<String, dynamic>.from(p);
    // Raw ObjectId string — wrap in a minimal map so the rest of the code works
    return <String, dynamic>{'_id': p.toString(), 'name': 'User', 'avatar': null};
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final myId = context.read<AuthProvider>().userId;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Messages",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: chatProvider.isLoadingConversations
                ? const Center(child: CircularProgressIndicator())
                : chatProvider.conversations.isEmpty
                ? const Center(child: Text("No messages yet"))
                : RefreshIndicator(
                    onRefresh: chatProvider.fetchConversations,
                    child: ListView.separated(
                      itemCount: chatProvider.conversations.length,
                      separatorBuilder: (context, index) =>
                          const Divider(indent: 80, height: 1),
                      itemBuilder: (context, index) {
                        final chat = chatProvider.conversations[index];

                        // Find the other participant — each entry may be a
                        // populated Map or a raw ObjectId String.
                        final rawParticipants = chat['participants'] as List? ?? [];
                        final participants = rawParticipants
                            .map(_normalizeParticipant)
                            .toList();

                        final otherUser = participants.firstWhere(
                          (p) => (p['_id'] ?? p['id']).toString() != myId,
                          orElse: () => <String, dynamic>{'name': 'Unknown User'},
                        );

                        final lastMsg = chat['lastMessage'];
                        final String msgText = lastMsg is Map
                            ? (lastMsg['text'] ?? 'Sent an image')
                            : 'No messages yet';

                        final String displayName =
                            (otherUser['name'] as String?)?.isNotEmpty == true
                                ? otherUser['name']
                                : 'Unknown';

                        return ListTile(
                          onTap: () => context.push(
                            '/chat-room',
                            extra: {
                              'conversationId': chat['_id'],
                              'recipient': otherUser,
                            },
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            radius: 28,
                            backgroundImage: otherUser['avatar'] != null
                                ? NetworkImage(otherUser['avatar'].toString())
                                : null,
                            child: otherUser['avatar'] == null
                                ? Text(displayName[0].toUpperCase())
                                : null,
                          ),
                          title: Text(
                            displayName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            msgText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
