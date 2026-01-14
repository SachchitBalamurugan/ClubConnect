import 'package:bpa_2026_event_app/cores/consts/consts.dart';
import 'package:bpa_2026_event_app/features/club/presentation/club_details.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> notifications = [];
  String? currentSchoolId;
  String? currentClubId;

  String? currentUserId;

  @override
  void initState() {
    super.initState();
    // Get current user ID
    currentUserId = FirebaseAuth.instance.currentUser?.uid;
    // Listen for foreground FCM messages and store in Firestore
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      if (message.data['type'] == 'event' ||
          message.data['type'] == 'message') {
        final notif = {
          'title': message.data['title'] ??
              message.notification?.title ??
              'Notification',
          'body': message.data['body'] ?? message.notification?.body ?? '',
          'clubId': message.data['clubId'],
          'schoolId': message.data['schoolId'],
          'type': message.data['type'],
          'timestamp': FieldValue.serverTimestamp(),
        };
        // Save to Firestore if clubId and schoolId are present
        if (notif['schoolId'] != null && notif['clubId'] != null) {
          await FirebaseFirestore.instance
              .collection('schools')
              .doc(notif['schoolId'])
              .collection('clubs')
              .doc(notif['clubId'])
              .collection('notifications')
              .add(notif);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collectionGroup('notifications')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            print('Error loading notifications: ${snapshot.error}');
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error loading notifications: \n${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }




          final docs = snapshot.data!.docs;
       
          return FutureBuilder<Map<String, Set<String>>>(
            future: _getUserMemberships(),
            builder: (context, membershipSnapshot) {
              if (!membershipSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final memberships = membershipSnapshot.data!;
              final filteredDocs = docs.where((doc) {
                final notif = doc.data() as Map<String, dynamic>;
                final clubId = notif['clubId'];
                final schoolId = notif['schoolId'];
                if (clubId == null || schoolId == null) return false;
                // Only show if user is a member (not owner) of this club
                final memberClubs = memberships['member'] ?? {};
                return memberClubs.contains('${schoolId}_$clubId');
              }).toList();
              if (filteredDocs.isEmpty) {
                return const Center(child: Text('No notifications'));
              }
              return ListView.builder(
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  final notif =
                      filteredDocs[index].data() as Map<String, dynamic>;
                  final title = notif['title'] ?? 'Notification';
                  final body = notif['body'] ?? '';
                  return ListTile(
                    style: ListTileStyle.list,
                    title: Text(title),
                    subtitle: Text(body),
                    trailing: Text(
                      notif['timestamp'] != null
                          ? DateFormat('MM/dd/yyyy HH:mm').format(
                              (notif['timestamp'] as Timestamp).toDate())
                          : 'No date',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    onTap: () {
                      if (notif['clubId'] != null &&
                          notif['schoolId'] != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ClubDetailScreen(
                              schoolId: notif['schoolId'],
                              clubId: notif['clubId'],
                            ),
                          ),
                        );
                      }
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

  Future<Map<String, Set<String>>> _getUserMemberships() async {
    final userId = currentUserId;
    if (userId == null) return {'member': {}, 'owner': {}};
    final memberClubs = <String>{};
    final ownerClubs = <String>{};
    final schoolsSnap =
        await FirebaseFirestore.instance.collection('schools').get();
    for (final schoolDoc in schoolsSnap.docs) {
      final schoolId = schoolDoc.id;
      final clubsSnap = await schoolDoc.reference.collection('clubs').get();
      for (final clubDoc in clubsSnap.docs) {
        final clubId = clubDoc.id;
        final clubData = clubDoc.data();
        // Check if user is owner
        if (clubData['createdBy'] != null &&
            clubData['createdBy']['uid'] == userId) {
          ownerClubs.add('${schoolId}_$clubId');
          continue;
        }
        // Check if user is a member
        final memberSnap =
            await clubDoc.reference.collection('members').doc(userId).get();
        if (memberSnap.exists) {
          memberClubs.add('${schoolId}_$clubId');
        }
      }
    }
    return {'member': memberClubs, 'owner': ownerClubs};
  }
}
