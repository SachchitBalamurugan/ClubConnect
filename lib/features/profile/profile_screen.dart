import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<Map<String, dynamic>> _getUserClubData(String uid) async {
    final schools =
        await FirebaseFirestore.instance.collection('schools').get();
    int totalPoints = 0;
    Set<String> allBadges = {};
    String? name;
    String? email;

    for (final school in schools.docs) {
      final clubs = await school.reference.collection('clubs').get();
      for (final club in clubs.docs) {
        final members = await club.reference
            .collection('members')
            .where('uid', isEqualTo: uid)
            .get();
        for (final member in members.docs) {
          final data = member.data();
          name ??= data['name'];
          email ??= data['email'];
          totalPoints += (data['points'] ?? 0) as int;
          final badges = (data['badges'] as List<dynamic>? ?? []);
          allBadges.addAll(badges.map((e) => e.toString()));
        }
      }
    }
    return {
      'name': name ?? 'No Name',
      'email': email ?? '',
      'points': totalPoints,
      'badges': allBadges.toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('Not logged in')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _getUserClubData(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(data['name']),
                subtitle: Text(data['email']),
              ),
              ListTile(
                leading: const Icon(Icons.badge),
                title: const Text('Badges'),
                subtitle: Text((data['badges'] as List<dynamic>).join(', ')),
              ),
              ListTile(
                leading: const Icon(Icons.star),
                title: const Text('Total Points'),
                subtitle: Text('${data['points']}'),
              ),
            ],
          );
        },
      ),
    );
  }
}
