import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RankingsScreen extends StatelessWidget {
  const RankingsScreen({super.key});

  Future<List<Map<String, dynamic>>> _getAllMembers() async {
    final schools =
        await FirebaseFirestore.instance.collection('schools').get();
    Map<String, Map<String, dynamic>> userMap = {};

    for (final school in schools.docs) {
      final clubs = await school.reference.collection('clubs').get();
      for (final club in clubs.docs) {
        final members = await club.reference.collection('members').get();
        for (final member in members.docs) {
          final data = member.data();
          final uid = data['uid'];
          if (uid == null) continue;
          userMap.putIfAbsent(
              uid,
              () => {
                    'name': data['name'] ?? 'No Name',
                    'badges': <String>{},
                    'points': 0,
                  });
          userMap[uid]!['points'] += (data['points'] ?? 0) as int;
          final badges = (data['badges'] as List<dynamic>? ?? []);
          (userMap[uid]!['badges'] as Set<String>)
              .addAll(badges.map((e) => e.toString()));
        }
      }
    }

    final users = userMap.values
        .map((u) => {
              'name': u['name'],
              'badges': (u['badges'] as Set<String>).toList(),
              'points': u['points'],
            })
        .toList();

    users.sort((a, b) => (b['points'] as int).compareTo(a['points'] as int));
    return users;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rankings')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _getAllMembers(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!;
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, i) {
              final data = users[i];
              return ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(data['name']),
                subtitle: Text(
                    'Badges: ${(data['badges'] as List<dynamic>).join(', ')}'),
                trailing: Text('${data['points']} pts'),
              );
            },
          );
        },
      ),
    );
  }
}
