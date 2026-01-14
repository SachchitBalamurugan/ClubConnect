

import 'package:bpa_2026_event_app/cores/consts/consts.dart';
import 'package:bpa_2026_event_app/features/club/services/messaging_service.dart';

class MessagingScreen extends StatelessWidget {
  final String clubId;
  final String? recipientUid; 
  final String? recipientName;
  const MessagingScreen(
      {super.key, required this.clubId, this.recipientUid, this.recipientName});

  @override
  Widget build(BuildContext context) {
    if (recipientUid != null) {
      // Direct message mode
      return _DirectChatScreen(
        recipientUid: recipientUid!,
        recipientName: recipientName ?? 'User',
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Club Messaging'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Direct Messages'),
              Tab(text: 'Group Chat'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _DirectMessagesTab(),
            _GroupChatTab(),
          ],
        ),
      ),
    );
  }
}

class _DirectMessagesTab extends StatelessWidget {
  const _DirectMessagesTab();
  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;
    return Center(
        child: Text('Tap a member to start a chat from club details.'));
  }
}

class _GroupChatTab extends StatefulWidget {
  const _GroupChatTab();
  @override
  State<_GroupChatTab> createState() => _GroupChatTabState();
}

class _GroupChatTabState extends State<_GroupChatTab> {
  final MessagingService _service = MessagingService();
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // You must pass the clubId to this widget in a real app
    final clubId = '';
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _service.groupChatStream(clubId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data!.docs;
              return ListView(
                children: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return ListTile(
                    title: Text(data['text'] ?? ''),
                    subtitle: Text(data['from'] ?? ''),
                  );
                }).toList(),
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
                  controller: _controller,
                  decoration:
                      const InputDecoration(hintText: 'Type a message...'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: () async {
                  if (_controller.text.trim().isNotEmpty) {
                    await _service.sendGroupMessage(
                        clubId, _controller.text.trim());
                    _controller.clear();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DirectChatScreen extends StatefulWidget {
  final String recipientUid;
  final String recipientName;
  const _DirectChatScreen(
      {required this.recipientUid, required this.recipientName});

  @override
  State<_DirectChatScreen> createState() => _DirectChatScreenState();
}

class _DirectChatScreenState extends State<_DirectChatScreen> {
  final MessagingService _service = MessagingService();
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chat with ${widget.recipientName}')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _service.directMessagesStream(widget.recipientUid),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                return ListView(
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final isMe =
                        data['from'] == FirebaseAuth.instance.currentUser!.uid;
                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            vertical: 2, horizontal: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue[100] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(data['text'] ?? ''),
                      ),
                    );
                  }).toList(),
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
                    controller: _controller,
                    decoration:
                        const InputDecoration(hintText: 'Type a message...'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () async {
                    if (_controller.text.trim().isNotEmpty) {
                      await _service.sendDirectMessage(
                          widget.recipientUid, _controller.text.trim());
                      _controller.clear();
                    }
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
