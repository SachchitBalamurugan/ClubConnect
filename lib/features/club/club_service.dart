import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'club_model.dart';

class ClubService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<List<Map<String, String>>> fetchSchools() async {
    final snap = await _db.collection('schools').orderBy('name').get();
    return snap.docs
        .map((d) => {
              'id': d.id,
              'name': (d.data()['name'] as String?) ?? '',
            })
        .toList();
  }

  Future<void> createClub({
    required String schoolId,
    required ClubModel club,
  }) async {
    final user = _auth.currentUser;
    final data = club.toFirestore();

    final payload = {
      ...data,
      'createdBy': {
        'uid': user?.uid,
        'email': user?.email,
      },
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .add(payload);
  }

  Stream<QuerySnapshot> watchClubs({
    required String schoolId,
    String? createdByUid,
  }) {
    Query query = _db
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .orderBy('createdAt', descending: true);

    if (createdByUid != null) {
      query = query.where('createdBy.uid', isEqualTo: createdByUid);
    }

    return query.snapshots();
  }
}
