import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RewardPointsScreen extends StatelessWidget {
  final String schoolId;
  final String clubId;

  const RewardPointsScreen(
      {super.key, required this.schoolId, required this.clubId});

  @override
  Widget build(BuildContext context) {
    final badges = [
      {'name': 'Attendance Star', 'points': 10},
      {'name': 'Participation Pro', 'points': 15},
      {'name': 'Leadership Legend', 'points': 20},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Reward Points & Badges')),
      body: ListView(
        children: badges.map((badge) {
          return ListTile(
            leading: const Icon(Icons.workspace_premium, color: Colors.amber),
            title: Text(badge['name'] as String),
            trailing: Text("+${badge['points']} pts"),
            onTap: () {
              // Show dialog to select member and reward badge
              showDialog(
                context: context,
                builder: (ctx) => RewardBadgeDialog(
                  schoolId: schoolId,
                  clubId: clubId,
                  badge: badge,
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

// Update RewardBadgeDialog to use schoolId
class RewardBadgeDialog extends StatefulWidget {
  final String schoolId;
  final String clubId;
  final Map badge;

  const RewardBadgeDialog({
    super.key,
    required this.schoolId,
    required this.clubId,
    required this.badge,
  });

  @override
  State<RewardBadgeDialog> createState() => _RewardBadgeDialogState();
}

class _RewardBadgeDialogState extends State<RewardBadgeDialog> {
  final Set<String> selectedMemberIds = {};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Reward '${widget.badge['name']}'"),
      content: SizedBox(
        width: double.maxFinite,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('schools')
              .doc(widget.schoolId)
              .collection('clubs')
              .doc(widget.clubId)
              .collection('members')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Error loading members');
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text('No members found in this club.');
            }
            final members = snapshot.data!.docs;
            return ListView.builder(
              shrinkWrap: true,
              itemCount: members.length,
              itemBuilder: (ctx, i) {
                final member = members[i].data() as Map<String, dynamic>;
                final memberId = members[i].id;
                final isSelected = selectedMemberIds.contains(memberId);

                return ListTile(
                  title: Text(member['name'] ?? 'Member'),
                  trailing: Checkbox(
                    value: isSelected,
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          selectedMemberIds.add(memberId);
                        } else {
                          selectedMemberIds.remove(memberId);
                        }
                      });
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          child: const Text("Cancel"),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          child: const Text("Reward Selected"),
          onPressed: () async {
            final badge = widget.badge;
            for (final memberId in selectedMemberIds) {
              final memberRef = FirebaseFirestore.instance
                  .collection('schools')
                  .doc(widget.schoolId)
                  .collection('clubs')
                  .doc(widget.clubId)
                  .collection('members')
                  .doc(memberId);

              final memberSnap = await memberRef.get();
              final memberData = memberSnap.data();

              await memberRef.update({
                'points': (memberData?['points'] ?? 0) + badge['points'],
                'badges': FieldValue.arrayUnion([badge['name']]),
              });
            }
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Badge rewarded to selected members!")),
            );
          },
        ),
      ],
    );
  }
}
