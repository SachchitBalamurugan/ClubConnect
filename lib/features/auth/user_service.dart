import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Auth state stream
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String schoolName,
  }) async {
    // 1) Create auth account
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user!.uid;

    // 2) Save user document
    await _db.collection('users').doc(uid).set({
      'name': name,
      'email': email,
      'school': schoolName,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 3) Ensure school exists
    final query = await _db
        .collection('schools')
        .where('name', isEqualTo: schoolName)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      await _db.collection('schools').add({'name': schoolName});
      return true;
    }
    return false;
  }

  Future<List<String>> fetchSchools() async {
    final snap = await _db.collection('schools').get();
    return snap.docs
        .map((d) => (d.data()['name'] as String?)?.trim())
        .whereType<String>()
        .toList();
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  Future<Map<String, dynamic>> ensureUserDoc(String uid,
      {String name = 'Student'}) async {
    final ref = _db.collection('users').doc(uid);
    final snap = await ref.get();
    if (!snap.exists) {
      final data = {'name': name, 'schoolId': null};
      await ref.set(data);
      return data;
    }
    return snap.data()!;
  }

  Future<void> updateUserSchool(String uid, String schoolId) async {
    await _db.collection('users').doc(uid).update({'schoolId': schoolId});
  }

  Future<void> signOut() async => _auth.signOut();
}
