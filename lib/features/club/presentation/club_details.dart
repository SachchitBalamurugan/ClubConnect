import 'package:bpa_2026_event_app/cores/consts/consts.dart';
import 'package:bpa_2026_event_app/features/club/widgets/calender_fetch.dart';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

Future<void> debugPrintAllEvents(String schoolId, String clubId) async {
  try {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .doc(clubId)
        .collection('events')
        .get();
    if (querySnapshot.docs.isEmpty) {
      print('No events found for club: $clubId');
      return;
    }
    print('--- All events for club: $clubId ---');
    for (final doc in querySnapshot.docs) {
      print('Event ID: \\${doc.id}');
      print('Data: \\${doc.data()}');
      print('-----------------------------');
    }
  } catch (e) {
    print('Error fetching events: $e');
  }
}

class ClubDetailScreen extends StatefulWidget {
  final String schoolId;
  final String clubId;
  final VoidCallback? onFavoriteToggle;
  final bool isFavorite;

  const ClubDetailScreen({
    super.key,
    required this.schoolId,
    required this.clubId,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  State<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen> {
  @override
  void initState() {
    super.initState();
    fetchSchoolCalendar();
  }

  // --- Notification helpers for message and attendance ---
  Future<void> createAndSendMessageNotification({
    required String schoolId,
    required String clubId,
    required String senderName,
    required String message,
    required List<String> memberFcmTokens, 
  }) async {
    final notificationData = {
      'title': 'New Message from $senderName',
      'body': message,
      'clubId': clubId,
      'schoolId': schoolId,
      'type': 'message',
      'timestamp': FieldValue.serverTimestamp(),
    };
    // Store notification in Firestore
    try {
      final notifRef = await FirebaseFirestore.instance
          .collection('schools')
          .doc(schoolId)
          .collection('clubs')
          .doc(clubId)
          .collection('notifications')
          .add(notificationData);
      debugPrint('Message notification stored with ID: \\${notifRef.id}');
    } catch (e) {
      debugPrint('Failed to store message notification: \\${e.toString()}');
    }
    // Send FCM notification to all members
    for (final fcmToken in memberFcmTokens) {
      if (fcmToken.isNotEmpty) {
        debugPrint('Sending message notification to FCM token: \\$fcmToken');
        await sendMessageNotification(
          fcmToken,
          notificationData['title']?.toString() ?? '',
          notificationData['body']?.toString() ?? '',
        );
      } else {
        debugPrint('No FCM token for member');
      }
    }
  }

  Future<DateTime?> showCustomCalendarDialog(
    BuildContext context,
    Set<String> unavailableDates,
  ) async {
    DateTime focusedDay = DateTime.now();
    DateTime? selectedDay;

    return showDialog<DateTime>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Date'),
          content: SizedBox(
            width: 350,
            height: 400,
            child: TableCalendar(
              firstDay: DateTime(2020, 1, 1),
              lastDay: DateTime(2100, 12, 31),
              focusedDay: focusedDay,
              selectedDayPredicate: (day) => isSameDay(selectedDay, day),
              onDaySelected: (day, _) {
                final key = DateFormat('yyyy-MM-dd').format(day);
                if (!unavailableDates.contains(key)) {
                  selectedDay = day;
                  Navigator.of(context).pop(day);
                }
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  final key = DateFormat('yyyy-MM-dd').format(day);
                  if (unavailableDates.contains(key)) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.7),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    );
                  }
                  return null;
                },
                disabledBuilder: (context, day, focusedDay) {
                  final key = DateFormat('yyyy-MM-dd').format(day);
                  if (unavailableDates.contains(key)) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.7),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                    );
                  }
                  return null;
                },
              ),
              enabledDayPredicate: (day) {
                final key = DateFormat('yyyy-MM-dd').format(day);
                return !unavailableDates.contains(key);
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> createAndSendAttendanceNotification({
    required String schoolId,
    required String clubId,
    required String attendeeName,
    required String attendanceStatus,
    required List<String> memberFcmTokens,
  }) async {
    final notificationData = {
      'title': 'Attendance Update',
      'body': '$attendeeName marked as $attendanceStatus',
      'clubId': clubId,
      'schoolId': schoolId,
      'type': 'attendance',
      'timestamp': FieldValue.serverTimestamp(),
    };
    // Store notification in Firestore
    await FirebaseFirestore.instance
        .collection('schools')
        .doc(schoolId)
        .collection('clubs')
        .doc(clubId)
        .collection('notifications')
        .add(notificationData);
    // Send FCM notification to all members
    for (final fcmToken in memberFcmTokens) {
      if (fcmToken.isNotEmpty) {
        await sendEventNotification(
          fcmToken,
          notificationData['title']?.toString() ?? '',
          notificationData['body']?.toString() ?? '',
        );
      }
    }
  }


 
 
 
 
 
 
  final TextEditingController _eventTitleController = TextEditingController();
  final TextEditingController _eventDescController = TextEditingController();
  final TextEditingController _eventLocationController =
      TextEditingController();
  final TextEditingController _eventTypeController = TextEditingController();
  final TextEditingController _eventNotesController = TextEditingController();
  DateTime? _eventDateTime;
  int? _eventMaxAttendees;
  bool _eventRsvpRequired = false;
  String? _eventImageUrl;

  // Add missing edit event dialog method
  void _showEditEventDialog(BuildContext context, ClubDetailViewModel vm,
      String eventId, Map<String, dynamic> event) {
    final titleController = TextEditingController(text: event['title'] ?? '');
    final descController =
        TextEditingController(text: event['description'] ?? '');
    final locationController =
        TextEditingController(text: event['location'] ?? '');
    final typeController =
        TextEditingController(text: event['eventType'] ?? '');
    final notesController = TextEditingController(text: event['notes'] ?? '');
    DateTime? dateTime = (event['dateTime'] is Timestamp)
        ? (event['dateTime'] as Timestamp).toDate()
        : null;
    int? maxAttendees = event['maxAttendees'];
    bool rsvpRequired = event['rsvpRequired'] ?? false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Edit Event'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  TextField(
                    controller: typeController,
                    decoration: const InputDecoration(labelText: 'Event Type'),
                  ),
                  TextField(
                    controller: notesController,
                    decoration:
                        const InputDecoration(labelText: 'Notes (optional)'),
                  ),
                  TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Max Attendees (optional)'),
                    onChanged: (val) {
                      maxAttendees = int.tryParse(val);
                    },
                  ),
                  Row(
                    children: [
                      const Text('RSVP Required'),
                      Checkbox(
                        value: rsvpRequired,
                        checkColor: Colors.green,
                        onChanged: (val) {
                          setState(() {
                            rsvpRequired = val ?? false;
                          });
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('Date & Time: '),
                      Text(dateTime != null
                          ? DateFormat('yyyy-MM-dd – kk:mm').format(dateTime)
                          : 'Not set'),
                      IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          // 1. Fetch school calendar data
                          final calendar = await fetchSchoolCalendar();

                          // 2. Build a set of unavailable dates (holidays + breaks)
                          final Set<String> unavailableDates = {};
                          for (final holiday in calendar['holidays']) {
                            unavailableDates.add(holiday['date']);
                          }
                          for (final brk in calendar['breaks']) {
                            DateTime start = DateTime.parse(brk['startDate']);
                            DateTime end = DateTime.parse(brk['endDate']);
                            for (var d = start;
                                !d.isAfter(end);
                                d = d.add(const Duration(days: 1))) {
                              unavailableDates
                                  .add(DateFormat('yyyy-MM-dd').format(d));
                            }
                          }

                          // 3. Show custom calendar dialog
                          final date = await showCustomCalendarDialog(
                              context, unavailableDates);

                          if (date == null) return;

                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );

                          if (time == null) return;

                          setState(() {
                            _eventDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        },
                      )
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (titleController.text.isEmpty ||
                      descController.text.isEmpty ||
                      dateTime == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Title, Description, and Date/Time required')));
                    return;
                  }
                  final eventData = {
                    'title': titleController.text,
                    'description': descController.text,
                    'dateTime': Timestamp.fromDate(dateTime),
                    'location': locationController.text,
                    'eventType': typeController.text,
                    'maxAttendees': maxAttendees,
                    'rsvpRequired': rsvpRequired,
                    'notes': notesController.text,
                  };
                  await FirebaseFirestore.instance
                      .collection('schools')
                      .doc(vm.schoolId)
                      .collection('clubs')
                      .doc(vm.clubId)
                      .collection('events')
                      .doc(eventId)
                      .update(eventData);
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _eventTitleController.dispose();
    _eventDescController.dispose();
    _eventLocationController.dispose();
    _eventTypeController.dispose();
    _eventNotesController.dispose();
    super.dispose();
  }

Widget eventsSection(bool isCreator, bool isMember, ClubDetailViewModel vm) {
  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Events",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF15156),
                  ),
                ),
                if (isCreator)
                  IconButton(
                    icon: const Icon(Icons.add, color: Color(0xFFF15156)),
                    tooltip: 'Create Event',
                    onPressed: () => _showCreateEventDialog(vm),
                  ),
              ],
            ),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('schools')
                  .doc(vm.schoolId)
                  .collection('clubs')
                  .doc(vm.clubId)
                  .collection('events')
                  .orderBy('dateTime', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Text("No events yet.",
                      style: TextStyle(color: Colors.grey));
                }
                final events = snapshot.data!.docs;
                return SizedBox(
                  height: getScreenSize(context).height * 0.3,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: events.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      final event =
                          events[index].data() as Map<String, dynamic>;
                      final eventId = events[index].id;
                      final attendees =
                          List<String>.from(event['attendees'] ?? []);
                      final isAttending = attendees.contains(vm.currentUid);

                      // Auto-update status to 'completed' if event dateTime is in the past and status is not 'completed'
                      if (event['dateTime'] != null &&
                          (event['dateTime'] as Timestamp)
                              .toDate()
                              .isBefore(DateTime.now()) &&
                          event['status'] != 'completed') {
                        FirebaseFirestore.instance
                            .collection('schools')
                            .doc(vm.schoolId)
                            .collection('clubs')
                            .doc(vm.clubId)
                            .collection('events')
                            .doc(eventId)
                            .update({'status': 'completed'});
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        child: InkWell(
                          onTap: () {
                            // Show attendees dialog when tapping the event card
                            _showEventAttendeesDialog(
                              context,
                              event['title'] ?? 'Event',
                              attendees,
                            );
                          },
                          child: Container(
                            width: getScreenSize(context).width * 0.8,
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(event['title'] ?? '',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    if (isCreator)
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit,
                                                color: Colors.blue),
                                            tooltip: 'Edit Event',
                                            onPressed: () {
                                              _showEditEventDialog(
                                                  context, vm, eventId, event);
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete,
                                                color: Colors.red),
                                            tooltip: 'Delete Event',
                                            onPressed: () async {
                                              await FirebaseFirestore.instance
                                                  .collection('schools')
                                                  .doc(vm.schoolId)
                                                  .collection('clubs')
                                                  .doc(vm.clubId)
                                                  .collection('events')
                                                  .doc(eventId)
                                                  .delete();
                                            },
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              Text(event['description'] ?? ''),
                              Text(
                                  'Date: ${event['dateTime'] != null ? DateFormat('yyyy-MM-dd – kk:mm').format((event['dateTime'] as Timestamp).toDate()) : ''}'),
                              Text('Location: ${event['location'] ?? ''}'),
                              if (event['eventType'] != null)
                                Text('Type: ${event['eventType']}'),
                              if (event['notes'] != null &&
                                  event['notes'].toString().isNotEmpty)
                                Text('Notes: ${event['notes']}'),
                              if (event['maxAttendees'] != null)
                                Text('Max Attendees: ${event['maxAttendees']}'),
                              Text('Status: ${event['status'] ?? 'upcoming'}'),
                              Text('Attendees: ${attendees.length}'),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (isMember)
                                    isAttending
                                        ? const Icon(Icons.check_circle,
                                            color: Colors.green)
                                        : ElevatedButton(
                                            onPressed: () async {
                                              await FirebaseFirestore.instance
                                                  .collection('schools')
                                                  .doc(vm.schoolId)
                                                  .collection('clubs')
                                                  .doc(vm.clubId)
                                                  .collection('events')
                                                  .doc(eventId)
                                                  .update({
                                                'attendees':
                                                    FieldValue.arrayUnion(
                                                        [vm.currentUid])
                                              });
                                            },
                                            child: const Text('Attend'),
                                          ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ));
                    },
                  ),
                );
              },
            ),
          ],
        ),
    
    );
  }

  void _showCreateEventDialog(ClubDetailViewModel vm) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          Map<String, dynamic> workCalendar = {};

          return AlertDialog(
            title: const Text('Create Event'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _eventTitleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  TextField(
                    controller: _eventDescController,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  TextField(
                    controller: _eventLocationController,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  TextField(
                    controller: _eventTypeController,
                    decoration: const InputDecoration(labelText: 'Event Type'),
                  ),
                  TextField(
                    controller: _eventNotesController,
                    decoration:
                        const InputDecoration(labelText: 'Notes (optional)'),
                  ),
                  TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Max Attendees (optional)'),
                    onChanged: (val) {
                      _eventMaxAttendees = int.tryParse(val);
                    },
                  ),
                  Row(
                    children: [
                      const Text('RSVP Required'),
                      Checkbox(
                        value: _eventRsvpRequired,
                        checkColor: Colors.green,
                        onChanged: (val) {
                          setState(() {
                            _eventRsvpRequired = val ?? false;
                          });
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('Date & Time: '),
                      Text(_eventDateTime != null
                          ? DateFormat('yyyy-MM-dd – kk:mm')
                              .format(_eventDateTime!)
                          : 'Not set'),
                      IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          // 1. Fetch school calendar data
                          final calendar = await fetchSchoolCalendar();

                          // 2. Build a set of unavailable dates (holidays + breaks)
                          final Set<String> unavailableDates = {};
                          for (final holiday in calendar['holidays']) {
                            unavailableDates.add(holiday['date']);
                          }
                          for (final brk in calendar['breaks']) {
                            DateTime start = DateTime.parse(brk['startDate']);
                            DateTime end = DateTime.parse(brk['endDate']);
                            for (var d = start;
                                !d.isAfter(end);
                                d = d.add(const Duration(days: 1))) {
                              unavailableDates
                                  .add(DateFormat('yyyy-MM-dd').format(d));
                            }
                          }

                          // 3. Show custom calendar dialog
                          final date = await showCustomCalendarDialog(
                              context, unavailableDates);

                          if (date == null) return;

                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );

                          if (time == null) return;

                          setState(() {
                            _eventDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (_eventTitleController.text.isEmpty ||
                      _eventDescController.text.isEmpty ||
                      _eventDateTime == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Title, Description, and Date/Time required')));
                    return;
                  }
                  final eventData = {
                    'title': _eventTitleController.text,
                    'description': _eventDescController.text,
                    'dateTime': Timestamp.fromDate(_eventDateTime!),
                    'location': _eventLocationController.text,
                    'organizerId': vm.currentUid,
                    'eventType': _eventTypeController.text,
                    'maxAttendees': _eventMaxAttendees,
                    'rsvpRequired': _eventRsvpRequired,
                    'attendees': <String>[],
                    'imageUrl': _eventImageUrl,
                    'status': 'upcoming',
                    'notes': _eventNotesController.text,
                  };

                  // Add event to Firestore
                  final eventRef = await FirebaseFirestore.instance
                      .collection('schools')
                      .doc(vm.schoolId)
                      .collection('clubs')
                      .doc(vm.clubId)
                      .collection('events')
                      .add(eventData);
                  debugPrint('Event created with ID: \\${eventRef.id}');

                  // Store notification in Firestore
                  final notificationData = {
                    'title': 'New Event: ${_eventTitleController.text}',
                    'body': _eventDescController.text,
                    'clubId': vm.clubId,
                    'schoolId': vm.schoolId,
                    'type': 'event',
                    'timestamp': FieldValue.serverTimestamp(),
                  };
                  try {
                    final notifRef = await FirebaseFirestore.instance
                        .collection('schools')
                        .doc(vm.schoolId)
                        .collection('clubs')
                        .doc(vm.clubId)
                        .collection('notifications')
                        .add(notificationData);
                    debugPrint(
                        'Notification document created with ID: \\${notifRef.id}');
                  } catch (e) {
                    debugPrint(
                        'Failed to create notification document: \\${e.toString()}');
                    print('Failed to create notification document: $e');
                  }

                  // Send notification to all club members
                  final membersSnapshot = await FirebaseFirestore.instance
                      .collection('schools')
                      .doc(vm.schoolId)
                      .collection('clubs')
                      .doc(vm.clubId)
                      .collection('members')
                      .get();
                  for (final memberDoc in membersSnapshot.docs) {
                    final memberData = memberDoc.data();
                    final fcmToken = memberData['fcmToken'];
                    if (fcmToken != null &&
                        fcmToken is String &&
                        fcmToken.isNotEmpty) {
                      debugPrint(
                          'Sending notification to FCM token: \\$fcmToken');
                      await sendEventNotification(
                        fcmToken,
                        'New Event: ${_eventTitleController.text}',
                        _eventDescController.text,
                      );
                    } else {
                      debugPrint(
                          'No valid FCM token for member: \\${memberDoc.id}');
                    }
                  }

                  _eventTitleController.clear();
                  _eventDescController.clear();
                  _eventLocationController.clear();
                  _eventTypeController.clear();
                  _eventNotesController.clear();
                  _eventDateTime = null;
                  _eventMaxAttendees = null;
                  _eventRsvpRequired = false;
                  _eventImageUrl = null;
                  Navigator.pop(context);
                },
                child: const Text('Create'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> sendEventNotification(
      String fcmToken, String title, String body) async {
    // place with your backend server url which is your pc ipv4 address
    const String backendUrl = 'http://ipv4 address /send-notification';
    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': fcmToken,
          'title': title,
          'body': body,
        }),
      );
      if (response.statusCode != 200) {
        print('Failed to send notification: ${response.body}');
        debugPrint('Failed to send notification: \\${response.body}');
      }
    } catch (e) {
      print('Failed to send notification: $e');
      debugPrint('Failed to send notification: \\$e');
    }
  }

  Future<void> sendAnnouncementNotification(
      String fcmToken, String title, String body) async {
    const String backendUrl = 'http://ipv4 address /send-notification';
    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': fcmToken,
          'title': title,
          'body': body,
        }),
      );
      if (response.statusCode != 200) {
        print('Failed to send announcement notification: ${response.body}');
        debugPrint(
            'Failed to send  announcement notification: \\${response.body}');
      }
    } catch (e) {
      print('Failed to send  announcement notification: $e');
      debugPrint('Failed to send announcement notification: \\$e');
    }
  }

  Future<void> sendMessageNotification(
      String fcmToken, String title, String body) async {
    const String backendUrl = 'http://ipv4 address /send-notification';
    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': fcmToken,
          'title': title,
          'body': body,
        }),
      );
      if (response.statusCode != 200) {
        print('Failed to send message notification: ${response.body}');
        debugPrint('Failed to send  message notification: \\${response.body}');
      }
    } catch (e) {
      print('Failed to send  message notification: $e');
      debugPrint('Failed to send message notification: \\$e');
    }
  }

  void _showEventAttendeesDialog(
    BuildContext context,
    String eventTitle,
    List<String> attendeeUids,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Attendees for "$eventTitle"'),
        content: SizedBox(
          width: 300,
          child: attendeeUids.isEmpty
              ? const Text('No attendees yet.')
              : FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchAttendeeNames(attendeeUids),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return const Text('Failed to load attendees');
                    }

                    final users = snapshot.data ?? [];

                    if (users.isEmpty) {
                      return const Text('No attendee data found.');
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text('${index + 1}'),
                          ),
                          title: Text(user['name']),
                        );
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchAttendeeNames(
      List<String> uids) async {
    debugPrint('Fetching attendees: $uids');

    if (uids.isEmpty) return [];

    final query = await FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, whereIn: uids)
        .get();

    final users = query.docs.map((doc) {
      final data = doc.data();
      return {
        'uid': doc.id,
        'name': data['name'] ?? doc.id,
      };
    }).toList();

    debugPrint('Final attendee list: $users');
    return users;
  }

  static const LinearGradient clubGradient = LinearGradient(
    colors: [
      Color(0xFFF15156),
      Color(0xFFFF8A80),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  Widget clubDriveSection(BuildContext context, bool isCreator, bool isMember,
      ClubDetailViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Upload Club Files",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF15156),
          ),
        ),
        const SizedBox(height: 12),
        if (isCreator)
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload PDF/DOC"),
              onPressed: () async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['pdf', 'doc', 'docx'],
                );
                if (result != null && result.files.single.path != null) {
                  final file = result.files.single;
                  final ref = FirebaseStorage.instance
                      .ref('clubs/${vm.clubId}/files/${file.name}');
                  await ref.putFile(File(file.path!));
                  final url = await ref.getDownloadURL();
                  await vm.addClubFile(url, file.name);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("File uploaded!")),
                  );
                }
              },
            ),
          ),
        Center(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: vm.clubFilesStream(),
            builder: (context, snapshot) {
              final files = snapshot.data ?? [];
              if (files.isEmpty) {
                return const Text(
                  "No files uploaded yet.",
                  style: TextStyle(color: Colors.grey),
                );
              }
              return Column(
                children: files.map((file) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.insert_drive_file,
                          color: Color(0xFFF15156)),
                      title: Text(file['name'] ?? 'File',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      onTap: () async {
                        final url = file['url'];
                        if (await canLaunchUrl(Uri.parse(url))) {
                          await launchUrl(Uri.parse(url),
                              mode: LaunchMode.externalApplication);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Could not open file")),
                          );
                        }
                      },
                      trailing: isCreator
                          ? IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await vm.deleteClubFile(file['url']);
                              },
                            )
                          : null,
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;
    final vm = ClubDetailViewModel(
      schoolId: widget.schoolId,
      clubId: widget.clubId,
      currentUid: currentUid,
    );

    debugPrintAllEvents(widget.schoolId, widget.clubId);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: StreamBuilder<DocumentSnapshot>(
        stream: vm.clubStream(),
        builder: (context, clubSnap) {
          if (!clubSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = clubSnap.data!.data() as Map<String, dynamic>;

          return StreamBuilder<DocumentSnapshot>(
            stream: vm.memberStream(),
            builder: (context, memberSnap) {
              bool isCreator = false;

              final isMember = memberSnap.data?.exists ?? false;
              if (data['createdBy']['uid'] == currentUid) {
                isCreator = true;
              } else if (memberSnap.hasData && memberSnap.data!.exists) {
                final memberData =
                    memberSnap.data!.data() as Map<String, dynamic>;
                if (memberData['role'] == 'admin') {
                  isCreator = true;
                }
              }

              return ListView(
                children: [
                  buildHeader(context, data, isCreator, isMember, vm),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      spacing: 10,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        infoCard(
                          "Schedule",
                          "${data['days']['from']} - ${data['days']['to']}\n${data['time']['from']} - ${data['time']['to']}",
                        ),

                        // reward points section

                        if (!isMember)
                          ListTile(
                            leading: const Icon(Icons.emoji_events),
                            title: const Text('Reward Points'),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RewardPointsScreen(
                                    schoolId: widget.schoolId,
                                    clubId: widget.clubId,
                                  ),
                                ),
                              );
                            },
                          ),

                        infoCard("Prerequisites", data['prerequisites']),
                        membersSection(isCreator, vm),
                        eventsSection(isCreator, isMember, vm),

                        announcementsSection(
                          context: context,
                          isCreator: isCreator,
                          isMember: isMember,
                          currentUid: currentUid,
                          vm: vm,
                        ),
                        // Club Drive section
                        if (!isMember)
                          clubDriveSection(context, isCreator, isMember, vm),
                        // Community posts section for this club
                        const SizedBox(height: 20),
                        if (isMember)
                          communityPostsSection(vm, currentUid, isMember),
                        if (isCreator) creatorControls(context, data, vm),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget buildHeader(BuildContext context, Map<String, dynamic> data,
      bool isCreator, bool isMember, ClubDetailViewModel vm) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 50, 20, 28),
      decoration: const BoxDecoration(
        gradient: clubGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 10,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  StreamBuilder<bool>(
                    stream: vm.isFavoriteStream(),
                    builder: (context, snapshot) {
                      final isFavorite = snapshot.data ?? false;
                      return IconButton(
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: Colors.white,
                        ),
                        onPressed: () => vm.toggleFavorite(isFavorite),
                        tooltip: isFavorite
                            ? 'Remove from favorites'
                            : 'Add to favorites',
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.message, color: Colors.white),
                    tooltip: 'Message Admin',
                    onPressed: () {
                      // Find admin UID (createdBy)
                      final adminUid = data['createdBy']?['uid'];
                      final adminName = data['createdBy']?['name'] ??
                          data['createdBy']?['email'] ??
                          'Admin';
                      if (adminUid != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MessagingScreen(
                              clubId: widget.clubId,
                              recipientUid: adminUid,
                              recipientName: adminName,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () {
                      final shareLink =
                          'https://clubconnect.app/club/${widget.schoolId}/${widget.clubId}';
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Share Club'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Share this link to invite others:'),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: SelectableText(
                                      shareLink,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.copy,
                                        size: 20, color: Colors.black),
                                    tooltip: 'Copy link',
                                    onPressed: () async {
                                      await Clipboard.setData(
                                          ClipboardData(text: shareLink));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Link copied to clipboard!')),
                                      );
                                    },
                                  ),
                                  // Facebook share
                                  IconButton(
                                    icon: const Icon(Icons.facebook,
                                        size: 22, color: Colors.blue),
                                    tooltip: 'Share on Facebook',
                                    onPressed: () async {
                                      final url =
                                          'https://www.facebook.com/sharer/sharer.php?u=$shareLink';
                                      await launchUrl(Uri.parse(url),
                                          mode: LaunchMode.externalApplication);
                                    },
                                  ),
                                  // WhatsApp share
                                  IconButton(
                                    icon: Icon(Icons.wechat_sharp,
                                        size: 22, color: Colors.green),
                                    tooltip: 'Share on WhatsApp',
                                    onPressed: () async {
                                      final url =
                                          'https://wa.me/?text=$shareLink';
                                      await launchUrl(Uri.parse(url),
                                          mode: LaunchMode.externalApplication);
                                    },
                                  ),
                                  // Gmail share
                                  IconButton(
                                    icon: const Icon(Icons.email,
                                        size: 22, color: Colors.red),
                                    tooltip: 'Share via Gmail',
                                    onPressed: () async {
                                      final url =
                                          'mailto:?subject=Join%20this%20club&body=$shareLink';
                                      await launchUrl(Uri.parse(url),
                                          mode: LaunchMode.externalApplication);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                    tooltip: 'Share Club',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            data['name'],
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (data['createdBy'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data['createdBy']['name'] != null)
                    Text(
                      'Owner: ${data['createdBy']['name']}',
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color.fromARGB(179, 19, 19, 19),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (data['createdBy']['email'] != null)
                    Text(
                      'Email: ${data['createdBy']['email']}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(150, 19, 19, 19),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  if (data['createdBy']['name'] == null &&
                      data['createdBy']['email'] == null)
                    Text(
                      'Owner UID: ${data['createdBy']['uid']}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color.fromARGB(150, 19, 19, 19),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            data['description'],
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          tagsRow(data['tags'] as List),
          const SizedBox(height: 8),
          if (!isCreator && !isMember) joinButton(vm),
          if (isMember && !isCreator) memberBadge(),
        ],
      ),
    );
  }

  Widget joinButton(ClubDetailViewModel vm) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFF15156),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onPressed: () async {
        // Get FCM token
        String? fcmToken;
        try {
          fcmToken = await FirebaseMessaging.instance.getToken();
        } catch (e) {
          debugPrint('Failed to get FCM token: $e');
        }
        // Call joinClub and then update member document with FCM token
        await vm.joinClub();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          // Update member document with FCM token
          await FirebaseFirestore.instance
              .collection('schools')
              .doc(vm.schoolId)
              .collection('clubs')
              .doc(vm.clubId)
              .collection('members')
              .doc(vm.currentUid)
              .set({'fcmToken': fcmToken}, SetOptions(merge: true));
          debugPrint('FCM token saved for member: ${vm.currentUid}');
        } else {
          debugPrint('No FCM token available for member: ${vm.currentUid}');
        }
      },
      child: const Text("Join Club",
          style: TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget memberBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        "You’re a member",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget tagsRow(List tags) {
    if (tags.isEmpty) return const SizedBox();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: tags.map((tag) {
        return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF15156)),
            ),
            child: Text(
              tag.toString(),
              style: const TextStyle(
                color: Color(0xFFF15156),
                fontWeight: FontWeight.bold,
              ),
            ));
      }).toList(),
    );
  }

  Widget membersSection(bool isCreator, ClubDetailViewModel vm) {
    return Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Members",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF15156),
          ),
        ),
        StreamBuilder<QuerySnapshot>(
          stream: vm.membersStream(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text("No members yet.",
                  style: TextStyle(color: Colors.grey));
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final memberData =
                    snapshot.data!.docs[index].data() as Map<String, dynamic>;
                final memberDoc = snapshot.data!.docs[index].reference;
                final memberUid = memberData['uid'];
                final memberName = memberData['name'] ?? 'Unknown';

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(memberName),
                    subtitle: Text(memberData['role'] ?? 'member'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.message,
                              color: Color(0xFFF15156)),
                          tooltip: 'Message',
                          onPressed: memberUid != null
                              ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => MessagingScreen(
                                        clubId: vm.clubId,
                                        recipientUid: memberUid,
                                        recipientName: memberName,
                                      ),
                                    ),
                                  );
                                }
                              : null,
                        ),
                        if (isCreator)
                          PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'remove') {
                                await vm.removeMember(memberDoc);
                              } else if (value == 'admin') {
                                await vm.updateMemberRole(memberDoc, 'admin');
                              } else if (value == 'member') {
                                await vm.updateMemberRole(memberDoc, 'member');
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'remove',
                                child: Text('Remove Member'),
                              ),
                              const PopupMenuItem(
                                value: 'admin',
                                child: Text('Make Admin'),
                              ),
                              const PopupMenuItem(
                                value: 'member',
                                child: Text('Make Member'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget announcementsSection({
    required BuildContext context,
    required bool isCreator,
    required bool isMember,
    required String currentUid,
    required ClubDetailViewModel vm,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Announcements",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFF15156),
              ),
            ),
            const Spacer(),
            if (isCreator)
              IconButton(
                icon: const Icon(Icons.add, color: Color(0xFFF15156)),
                onPressed: () => addAnnouncementDialog(context, vm),
              ),
          ],
        ),
        StreamBuilder<QuerySnapshot>(
          stream: vm.announcementsStream(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text(
                "No announcements yet.",
                style: TextStyle(color: Colors.grey),
              );
            }

            // Filter announcements based on visibility
            final filteredDocs = snapshot.data!.docs.where((doc) {
              final a = doc.data() as Map<String, dynamic>;
              final visibility = a['visibility'] ?? 'public';
              if (visibility == 'public') return true;
              // private: only members or creator can see
              return isMember || isCreator;
            }).toList();

            if (filteredDocs.isEmpty) {
              return const Text(
                "No announcements available.",
                style: TextStyle(color: Colors.grey),
              );
            }

            return Column(
              children: filteredDocs.map((doc) {
                final a = doc.data() as Map<String, dynamic>;
                final canDelete = isCreator && a['createdBy'] == currentUid;
                final visibility = a['visibility'] ?? 'public';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a['text']),
                            if (visibility == 'private')
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  '(Private)',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (canDelete)
                        IconButton(
                          icon: const Icon(Icons.delete,
                              size: 18, color: Colors.red),
                          onPressed: () => vm.deleteAnnouncement(doc.reference),
                        ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget creatorControls(
      BuildContext context, Map<String, dynamic> data, ClubDetailViewModel vm) {
    return Column(
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF15156),
            minimumSize: const Size(double.infinity, 48),
          ),
          icon: const Icon(Icons.edit),
          label: const Text("Edit Club"),
          onPressed: () => editClubDialog(context, data, vm),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            minimumSize: const Size(double.infinity, 48),
          ),
          icon: const Icon(Icons.delete),
          label: const Text("Delete Club"),
          onPressed: () async {
            await vm.deleteClub();
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  void addAnnouncementDialog(BuildContext context, ClubDetailViewModel vm) {
    final controller = TextEditingController();
    String visibility = 'public';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("New Announcement"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: "Write an announcement...",
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text("Visibility: "),
                  Expanded(
                    child: Row(
                      children: [
                        Radio<String>(
                          value: 'public',
                          groupValue: visibility,
                          onChanged: (val) => setState(() => visibility = val!),
                        ),
                        const Text('Public'),
                        Radio<String>(
                          value: 'private',
                          groupValue: visibility,
                          onChanged: (val) => setState(() => visibility = val!),
                        ),
                        const Text('Private'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) return;
                await vm.addAnnouncement(controller.text.trim(),
                    visibility: visibility);

                // Prepare notification data
                final notificationData = {
                  'title': 'New Announcement',
                  'body': controller.text.trim(),
                  'clubId': vm.clubId,
                  'schoolId': vm.schoolId,
                  'type': 'announcement',
                  'timestamp': FieldValue.serverTimestamp(),
                };
                try {
                  final notifRef = await FirebaseFirestore.instance
                      .collection('schools')
                      .doc(vm.schoolId)
                      .collection('clubs')
                      .doc(vm.clubId)
                      .collection('notifications')
                      .add(notificationData);
                  debugPrint(
                      'Announcement notification stored with ID: \\${notifRef.id}');
                } catch (e) {
                  debugPrint(
                      'Failed to store announcement notification: \\${e.toString()}');
                }

                // Fetch all member FCM tokens
                final membersSnapshot = await FirebaseFirestore.instance
                    .collection('schools')
                    .doc(vm.schoolId)
                    .collection('clubs')
                    .doc(vm.clubId)
                    .collection('members')
                    .get();

                for (final memberDoc in membersSnapshot.docs) {
                  final memberData = memberDoc.data();
                  final fcmToken = memberData['fcmToken'];
                  if (fcmToken != null &&
                      fcmToken is String &&
                      fcmToken.isNotEmpty) {
                    debugPrint(
                        'Sending announcement notification to FCM token: \\$fcmToken');
                    await sendAnnouncementNotification(
                      fcmToken,
                      'New Announcement',
                      controller.text.trim(),
                    );
                  } else {
                    debugPrint('No FCM token for member: \\${memberDoc.id}');
                  }
                }

                Navigator.pop(dialogContext);
              },
              child: const Text("Post"),
            ),
          ],
        ),
      ),
    );
  }

  void editClubDialog(
      BuildContext context, Map<String, dynamic> data, ClubDetailViewModel vm) {
    final descriptionController =
        TextEditingController(text: data['description']);
    final dayFromController = TextEditingController(text: data['days']['from']);
    final dayToController = TextEditingController(text: data['days']['to']);
    final timeFromController =
        TextEditingController(text: data['time']['from']);
    final timeToController = TextEditingController(text: data['time']['to']);
    final tagsController =
        TextEditingController(text: (data['tags'] as List).join(", "));
    final prereqController = TextEditingController(text: data['prerequisites']);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Edit Club"),
        content: SingleChildScrollView(
          child: Column(
            spacing: 10.0,
            children: [
              PrimaryTextfield(
                textInputType: TextInputType.text,
                controller: descriptionController,
                labelText: 'Description',
              ),
              PrimaryTextfield(
                textInputType: TextInputType.text,
                controller: dayFromController,
                labelText: "Schedule From",
              ),
              PrimaryTextfield(
                textInputType: TextInputType.text,
                controller: dayToController,
                labelText: "Schedule To",
              ),
              PrimaryTextfield(
                textInputType: TextInputType.text,
                controller: timeFromController,
                labelText: "Time From",
              ),
              PrimaryTextfield(
                textInputType: TextInputType.text,
                controller: timeToController,
                labelText: "Time To",
              ),
              PrimaryTextfield(
                  textInputType: TextInputType.text,
                  controller: tagsController,
                  labelText: "Tags (comma separated)"),
              PrimaryTextfield(
                textInputType: TextInputType.text,
                controller: prereqController,
                labelText: "Prerequisites",
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await vm.updateClub({
                'description': descriptionController.text.trim(),
                'days': {
                  'from': dayFromController.text.trim(),
                  'to': dayToController.text.trim(),
                },
                'time': {
                  'from': timeFromController.text.trim(),
                  'to': timeToController.text.trim(),
                },
                'tags': tagsController.text
                    .trim()
                    .split(',')
                    .map((e) => e.trim())
                    .toList(),
                'prerequisites': prereqController.text.trim(),
              });
              Navigator.pop(dialogContext);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget infoCard(String title, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFF15156),
            ),
          ),
          const SizedBox(height: 6),
          Text(content),
        ],
      ),
    );
  }

  Widget communityPostsSection(
      ClubDetailViewModel vm, String currentUid, bool isMember) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Community Posts",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF15156),
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: vm.communityPostsStream(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text("No posts yet.",
                  style: TextStyle(color: Colors.grey));
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final postDoc = snapshot.data!.docs[index];
                final post = postDoc.data() as Map<String, dynamic>;
                final isOwner = post['userId'] == currentUid;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundImage: post['userPhotoUrl'] != null
                                  ? NetworkImage(post['userPhotoUrl'])
                                  : null,
                              child: post['userPhotoUrl'] == null
                                  ? Icon(Icons.person)
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Text(post['userName'] ?? 'Unknown',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            const Spacer(),
                            if (isOwner) ...[
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    size: 20, color: Colors.blue),
                                tooltip: 'Edit',
                                onPressed: () {
                                  final editController = TextEditingController(
                                      text: post['comment']);
                                  showDialog(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: const Text("Edit Comment"),
                                      content: TextField(
                                        controller: editController,
                                        maxLines: 3,
                                        decoration: const InputDecoration(
                                          hintText: "Edit your comment...",
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(dialogContext),
                                          child: const Text("Cancel"),
                                        ),
                                        ElevatedButton(
                                          onPressed: () async {
                                            final newComment =
                                                editController.text.trim();
                                            if (newComment.isNotEmpty) {
                                              await vm.editCommunityPost(
                                                  postDoc.reference,
                                                  newComment);
                                            }
                                            Navigator.pop(dialogContext);
                                          },
                                          child: const Text("Save"),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    size: 20, color: Colors.red),
                                tooltip: 'Delete',
                                onPressed: () async {
                                  await vm
                                      .deleteCommunityPost(postDoc.reference);
                                },
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(post['comment'] ?? '',
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                post['likedBy'] != null &&
                                        (post['likedBy'] as List)
                                            .contains(currentUid)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                              ),
                              onPressed: () => vm.toggleLikeOnPost(postDoc),
                            ),
                            Text('${(post['likedBy'] as List? ?? []).length}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 16),
        if (isMember)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: vm.communityCommentController,
                      decoration: const InputDecoration(
                        hintText: "Write a comment...",
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFFF15156)),
                    onPressed: () => vm.addCommunityPost(),
                  ),
                ],
              ),
            ),
          ),
        if (!isMember)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              "You must be a member to post a comment.",
              style: const TextStyle(color: Colors.grey),
            ),
          ),
      ],
    );
  }
}
