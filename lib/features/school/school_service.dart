import 'package:cloud_firestore/cloud_firestore.dart';

class SchoolService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Map<String, String>>> fetchSchools() async {
    final snap = await _db.collection('schools').orderBy('name').get();
    return snap.docs
        .map((d) => {
              'id': d.id,
              'name': (d.data()['name'] as String?) ?? '',
            })
        .toList();
  }

  Future<String> addSchool(String name) async {
    final doc = await _db.collection('schools').add({'name': name});
    return doc.id;
  }
}
