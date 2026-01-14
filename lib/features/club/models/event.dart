class Event {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final String location;
  final String organizerId;
  final String eventType;
  final int? maxAttendees;
  final bool rsvpRequired;
  final List<String> attendees;
  final String? imageUrl;
  final String status; 
  final String? notes;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.location,
    required this.organizerId,
    required this.eventType,
    this.maxAttendees,
    required this.rsvpRequired,
    required this.attendees,
    this.imageUrl,
    required this.status,
    this.notes,
  });
}
