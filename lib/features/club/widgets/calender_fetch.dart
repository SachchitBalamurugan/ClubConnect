
import 'dart:convert';
import 'dart:core';
import 'package:bpa_2026_event_app/cores/consts/consts.dart';
import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> fetchWorkCalendar(
  int year,
  int month,
) async {
  final response = await http.get(
    Uri.parse(
      'https://user-api.simplybook.me/admin/work_calendar?year=$year&month=$month&timezone=UTC',
    ),
    headers: {
      'Authorization': 'Bearer TOKEN',
      'Content-Type': 'application/json',
    },
  );

  print('Status code: ${response.statusCode}');
  print('Response body: ${response.body}');
  if (response.statusCode == 200) {
    return json.decode(response.body) as Map<String, dynamic>;
  } else {
    throw Exception('Failed to load work calendar');
  }
}

Future<Map<String, dynamic>> fetchSchoolCalendar() async {
  final response = await http.get(
    Uri.parse(
      'https://api.schools-calendar.com/calendar'
      '?district_id=tx-houston-isd'
      '&zip=77001'
      '&year=2025-26',
    ),
    headers: {
      'X-API-Key': 'scal_JTKa7LozfA7C8sbnTVNSwJ',
      'Content-Type': 'application/json',
    },
  );

  print('Status code: ${response.statusCode}');
  print('Response body: ${response.body}');
  if (response.statusCode == 200) {
    return json.decode(response.body) as Map<String, dynamic>;
  } else {
    throw Exception('Failed to load school calendar');
  }
}


