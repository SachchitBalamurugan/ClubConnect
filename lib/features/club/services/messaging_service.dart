import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MessagingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  String getDirectChatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  Stream<QuerySnapshot> directMessagesStream(String otherUid) {
    final chatId = getDirectChatId(currentUid, otherUid);
    return _firestore
        .collection('messages')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots();
  }

  Future<void> sendDirectMessage(String otherUid, String text) async {
    final chatId = getDirectChatId(currentUid, otherUid);
    final path = 'messages/$chatId/messages';
    print('MessagingService: Sending direct message to Firestore path: $path');
    await _firestore.collection('messages').doc(chatId).set(
        {'created': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    await _firestore
        .collection('messages')
        .doc(chatId)
        .collection('messages')
        .add({
      'from': currentUid,
      'to': otherUid,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> groupChatStream(String clubId) {
    return _firestore
        .collection('clubs')
        .doc(clubId)
        .collection('group_chat')
        .orderBy('timestamp')
        .snapshots();
  }

  Future<void> sendGroupMessage(String clubId, String text) async {
    await _firestore
        .collection('clubs')
        .doc(clubId)
        .collection('group_chat')
        .add({
      'from': currentUid,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
