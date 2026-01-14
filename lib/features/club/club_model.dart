class ClubModel {
  final String id;
  final String name;
  final String description;
  final List<String> tags;
  final Days days;
  final Time time;
  final CreatedBy createdBy;
  final String difficulty;
  final String prerequisites;
  final DateTime createdAt;

  ClubModel({
    required this.id,
    required this.name,
    required this.description,
    required this.tags,
    required this.days,
    required this.time,
    required this.createdBy,
    required this.difficulty,
    required this.prerequisites,
    required this.createdAt,
  });

  factory ClubModel.fromMap(Map<String, dynamic> map) {
    return ClubModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      tags: List<String>.from(map['tags'] as List<dynamic>),
      days: Days.fromMap(map['days'] as Map<String, dynamic>),
      time: Time.fromMap(map['time'] as Map<String, dynamic>),
      createdBy: CreatedBy.fromMap(map['createdBy'] as Map<String, dynamic>),
      difficulty: map['difficulty'] as String,
      prerequisites: map['prerequisites'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  factory ClubModel.fromFirestore(String id, Map<String, dynamic> data) {
    final rawCreated = data['createdAt'];
    DateTime created;
    if (rawCreated == null) {
      created = DateTime.now();
    } else if (rawCreated is DateTime) {
      created = rawCreated;
    } else if (rawCreated is String) {
      created = DateTime.tryParse(rawCreated) ?? DateTime.now();
    } else {
      try {
        final toDate = (rawCreated as dynamic).toDate as DateTime Function();
        created = toDate();
      } catch (_) {
        created = DateTime.now();
      }
    }

    return ClubModel(
      id: id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      tags: List<String>.from((data['tags'] as List?) ?? const []),
      days: Days.fromMap(
          (data['days'] as Map?)?.cast<String, dynamic>() ?? const {}),
      time: Time.fromMap(
          (data['time'] as Map?)?.cast<String, dynamic>() ?? const {}),
      createdBy: CreatedBy.fromMap(
          (data['createdBy'] as Map?)?.cast<String, dynamic>() ?? const {}),
      difficulty: data['difficulty'] as String? ?? '',
      prerequisites: data['prerequisites'] as String? ?? '',
      createdAt: created,
    );
  }

  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'tags': tags,
      'days': days.toMap(),
      'time': time.toMap(),
      'createdBy': createdBy.toMap(),
      'difficulty': difficulty,
      'prerequisites': prerequisites,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'tags': tags,
      'days': days.toMap(),
      'time': time.toMap(),
      'createdBy': createdBy.toMap(),
      'difficulty': difficulty,
      'prerequisites': prerequisites,
    };
  }
}

// days model for club meeting days

class Days {
  final String fromDay;
  final String toDay;

  Days({
    required this.fromDay,
    required this.toDay,
  });

  factory Days.fromMap(Map<String, dynamic> map) {
    return Days(
      fromDay: map['from'] as String,
      toDay: map['to'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'from': fromDay,
      'to': toDay,
    };
  }
}

// time model for club meeting times
class Time {
  final String fromTime;
  final String toTime;

  Time({
    required this.fromTime,
    required this.toTime,
  });

  factory Time.fromMap(Map<String, dynamic> map) {
    return Time(
      fromTime: map['from'] as String,
      toTime: map['to'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'from': fromTime,
      'to': toTime,
    };
  }
}

// createdBy model for club creator info
class CreatedBy {
  final String uid;
  final String email;
  CreatedBy({
    required this.uid,
    required this.email,
  });

  factory CreatedBy.fromMap(Map<String, dynamic> map) {
    return CreatedBy(
      uid: map['uid'] as String,
      email: map['email'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
    };
  }
}
