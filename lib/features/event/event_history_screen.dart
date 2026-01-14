import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';

class EventHistoryScreen extends StatelessWidget {
  final List<EventRecord> events;
  const EventHistoryScreen({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final attendedEvents =
        events.where((e) => (e.status.toLowerCase() == 'completed')).toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Joined Events History'),
          bottom: const TabBar(
            labelColor: Colors.black,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Attended'),
            ],
          ),
        ),
        body: events.isEmpty
            ? const Center(child: Text('No events joined yet.'))
            : TabBarView(
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Export Upcoming Events to PDF'),
                          onPressed: () async {
                            final upcomingEvents = events
                                .where((e) =>
                                    (e.status.toLowerCase() == 'upcoming'))
                                .toList();
                            await _exportEventsToPdf(
                                upcomingEvents, 'Upcoming Events', context);
                          },
                        ),
                      ),
                      Expanded(
                        child: _eventList(
                            events
                                .where((e) =>
                                    (e.status.toLowerCase() == 'upcoming'))
                                .toList(),
                            'No upcoming events.'),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Total Events Attended = ${attendedEvents.length}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Export Attended Events to PDF'),
                          onPressed: () async {
                            await _exportEventsToPdf(
                                attendedEvents, 'Attended Events', context);
                          },
                        ),
                      ),
                      Expanded(
                        child: _eventList(
                          attendedEvents,
                          'No attended events.',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _exportEventsToPdf(
      List<EventRecord> events, String title, BuildContext context) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(title,
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 16),
              ...events.map((e) => pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 12),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Name: ${e.name}',
                            style: pw.TextStyle(
                                fontSize: 16, fontWeight: pw.FontWeight.bold)),
                        pw.Text('Description: ${e.description}'),
                        pw.Text('Date: ${e.date}'),
                        pw.Text('Location: ${e.location}'),
                        pw.Text('Type: ${e.type}'),
                        pw.Text('Note: ${e.note}'),
                      ],
                    ),
                  ))
            ],
          );
        },
      ),
    );

    try {
      Directory? downloadsDir;
    
      if (Platform.isAndroid) {
        downloadsDir = Directory('/storage/emulated/0/Download');
      } else if (Platform.isIOS) {
        downloadsDir = await getApplicationDocumentsDirectory();
      } else {
        downloadsDir = await getDownloadsDirectory();
      }
      final file = File(
          '${downloadsDir!.path}/${title.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());
      print('PDF exported: ${file.path}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF exported to Downloads: ${file.path}')),
      );
    } catch (e) {
      print('Error exporting PDF: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to export PDF: $e')),
      );
    }
  }
}

Widget _eventList(List<EventRecord> events, String emptyText) {
  if (events.isEmpty) {
    return Center(child: Text(emptyText));
  }
  return ListView.builder(
    itemCount: events.length,
    itemBuilder: (context, index) {
      final event = events[index];
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: ListTile(
          title: Text(event.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Description: ${event.description}'),
              Text('Date: ${event.date}'),
              Text('Location: ${event.location}'),
              Text('Type: ${event.type}'),
              Text('Note: ${event.note}'),
            ],
          ),
        ),
      );
    },
  );
}

class EventRecord {
  final String name;
  final String description;
  final String date;
  final String location;
  final String type;
  final String note;
  final String status;

  EventRecord({
    required this.name,
    required this.description,
    required this.date,
    required this.location,
    required this.type,
    required this.note,
    required this.status,
  });

  factory EventRecord.fromMap(Map<String, dynamic> map) {
    return EventRecord(
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      date: map['date'] ?? '',
      location: map['location'] ?? '',
      type: map['type'] ?? '',
      note: map['note'] ?? '',
      status: map['status'] ?? '',
    );
  }
}
