import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'messaging_screen.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;

    final firestore = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection('messages').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final allChatIds = snapshot.data!.docs.map((doc) => doc.id).toList();

          print(
              'All chat document IDs: ${snapshot.data!.docs.map((doc) => doc.id).toList()}');
          print(
              'InboxScreen: All chat document IDs in Firestore: ${allChatIds.join(', ')}');
          print('InboxScreen: Current user UID: $currentUid');
          for (final doc in snapshot.data!.docs) {
            final chatId = doc.id;
            final participants =
                chatId.contains(',') ? chatId.split(',') : chatId.split('_');
            print(
                'DEBUG: chatId: $chatId | participants: ${participants.join(' | ')}');
          }
          final chatDocs = snapshot.data!.docs.where((doc) {
            final chatId = doc.id;
            final participants =
                chatId.contains(',') ? chatId.split(',') : chatId.split('_');
            print(
                'Checking chatId: $chatId with participants: ${participants.join(', ')}');
            return participants.contains(currentUid);
          }).toList();
          print(
              'InboxScreen: Filtered chat IDs: ${chatDocs.map((d) => d.id).join(', ')}');
          if (chatDocs.isEmpty) {
            print(
                'InboxScreen: No chat documents found for current user (participant check).');
            return const Center(child: Text('No messages yet.'));
          }
          return ListView.builder(
            itemCount: chatDocs.length,
            itemBuilder: (context, index) {
              final chatId = chatDocs[index].id;
              return StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection('messages')
                    .doc(chatId)
                    .collection('messages')
                    .orderBy('timestamp', descending: true)
                    .limit(1)
                    .snapshots(),
                builder: (context, msgSnap) {
                  if (!msgSnap.hasData || msgSnap.data!.docs.isEmpty) {
                    return const SizedBox();
                  }
                  final msg =
                      msgSnap.data!.docs.first.data() as Map<String, dynamic>;
                  final fromUid = msg['from'];
                  final toUid = msg['to'];
                  // Determine the other participant
                  final otherUid = fromUid == currentUid ? toUid : fromUid;
                  return FutureBuilder<DocumentSnapshot>(
                    future: firestore.collection('users').doc(otherUid).get(),
                    builder: (context, userSnap) {
                      if (!userSnap.hasData) {
                        return const ListTile(title: Text('Loading...'));
                      }
                      final userData =
                          userSnap.data!.data() as Map<String, dynamic>?;
                      final name = userData?['name'] ?? 'Unknown';
                      final photoUrl = userData?['photoUrl'];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage:
                              photoUrl != null ? NetworkImage(photoUrl) : null,
                          child: photoUrl == null
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        title: Text(name),
                        subtitle: Text(msg['text'] ?? ''),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MessagingScreen(
                                clubId: '',
                                recipientUid: otherUid,
                                recipientName: name,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
