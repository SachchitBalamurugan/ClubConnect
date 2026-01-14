import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ClubDetailViewModel {
  final String schoolId;
  final String clubId;
  final String currentUid;
  final TextEditingController communityCommentController =
      TextEditingController();

  ClubDetailViewModel({
    required this.schoolId,
    required this.clubId,
    required this.currentUid,
  });

  DocumentReference get clubRef => FirebaseFirestore.instance
      .collection('schools')
      .doc(schoolId)
      .collection('clubs')
      .doc(clubId);

  DocumentReference get memberRef =>
      clubRef.collection('members').doc(currentUid);

  CollectionReference get membersCollection => clubRef.collection('members');

  CollectionReference get announcementsCollection =>
      clubRef.collection('announcements');

  Stream<DocumentSnapshot> clubStream() => clubRef.snapshots();

  Stream<DocumentSnapshot> memberStream() => memberRef.snapshots();

  Stream<QuerySnapshot> membersStream() =>
      membersCollection.orderBy('joinedAt').snapshots();

  Stream<QuerySnapshot> announcementsStream() => announcementsCollection
      .orderBy('createdAt', descending: true)
      .snapshots();

  Future<void> joinClub() async {
    final userSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUid)
        .get();
    final userName = userSnap.data()?['name'] ?? 'Unknown';

    await memberRef.set({
      'uid': currentUid,
      'name': userName,
      'joinedAt': Timestamp.now(),
      'role': 'member',
    });
  }

  Future<void> removeMember(DocumentReference memberDoc) async {
    await memberDoc.delete();
  }

  Future<void> updateMemberRole(
      DocumentReference memberDoc, String role) async {
    await memberDoc.update({'role': role});
  }

  Future<void> addAnnouncement(String text,
      {String visibility = 'public'}) async {
    await announcementsCollection.add({
      'text': text,
      'createdAt': Timestamp.now(),
      'createdBy': currentUid,
      'visibility': visibility,
    });
  }

  Future<void> deleteAnnouncement(DocumentReference doc) async {
    await doc.delete();
  }

  Future<void> updateClub(Map<String, dynamic> data) async {
    await clubRef.update(data);
  }

  Future<void> deleteClub() async {
    await clubRef.delete();
  }

  DocumentReference get favoriteRef => FirebaseFirestore.instance
      .collection('users')
      .doc(currentUid)
      .collection('favorites')
      .doc(clubId);

  Stream<bool> isFavoriteStream() {
    return favoriteRef.snapshots().map((doc) => doc.exists);
  }

  Future<void> toggleFavorite(bool isFavorite) async {
    if (isFavorite) {
      await favoriteRef.delete();
    } else {
      await favoriteRef.set({'clubId': clubId});
    }
  }

  Stream<QuerySnapshot> communityPostsStream() {
    return FirebaseFirestore.instance
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .doc(clubId)
        .collection('communityPosts')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> toggleLikeOnPost(DocumentSnapshot postDoc) async {
    final currentUid = this.currentUid;
    final postData = postDoc.data() as Map<String, dynamic>;
    final likedBy = List<String>.from(postData['likedBy'] ?? []);
    if (likedBy.contains(currentUid)) {
      likedBy.remove(currentUid);
    } else {
      likedBy.add(currentUid);
    }
    await postDoc.reference.update({'likedBy': likedBy});
  }

  Future<void> addCommunityPost() async {
    final comment = communityCommentController.text.trim();
    if (comment.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final userName = userDoc.data()?['name'] ?? 'Unknown';

    await FirebaseFirestore.instance
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .doc(clubId)
        .collection('communityPosts')
        .add({
      'comment': comment,
      'userId': user.uid,
      'userName': userName,
      'userPhotoUrl': user.photoURL,
      'likedBy': [],
      'createdAt': FieldValue.serverTimestamp(),
    });

    communityCommentController.clear();
  }

  Future<void> editCommunityPost(
      DocumentReference postRef, String newComment) async {
    await postRef.update({'comment': newComment});
  }

  Future<void> deleteCommunityPost(DocumentReference postRef) async {
    await postRef.delete();
  }

  Stream<String?> clubDriveLinkStream() {
    return clubRef.snapshots().map((snapshot) {
      final data = snapshot.data() as Map<String, dynamic>?;
      return data?['driveLink'] as String?;
    });
  }

  Future<void> setClubDriveLink(String link) async {
    await FirebaseFirestore.instance
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .doc(clubId)
        .update({'driveLink': link});
  }

  Stream<List<Map<String, dynamic>>> clubFilesStream() {
    return FirebaseFirestore.instance
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .doc(clubId)
        .collection('files')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Future<void> addClubFile(String url, String name) async {
    await FirebaseFirestore.instance
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .doc(clubId)
        .collection('files')
        .add({'url': url, 'name': name});
  }

  Future<void> deleteClubFile(String url) async {
    final filesRef = FirebaseFirestore.instance
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .doc(clubId)
        .collection('files');
    final query = await filesRef.where('url', isEqualTo: url).get();
    for (var doc in query.docs) {
      await doc.reference.delete();
    }
  }

 




}
