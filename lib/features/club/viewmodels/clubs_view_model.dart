import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../auth/user_service.dart';
import '../club_service.dart';
import '../../school/school_service.dart';

enum ClubsTab { explore, myClubs, favorites }

class ClubsViewModel extends ChangeNotifier {
  final UserService _userService;
  final ClubService _clubService;
  final SchoolService _schoolService;

  ClubsViewModel(this._userService, this._clubService, this._schoolService);

  // State
  ClubsTab activeTab = ClubsTab.explore;
  String searchQuery = '';
  String? selectedTag;
  String? selectedDay;
  TimeOfDay? fromTime;
  TimeOfDay? toTime;

  String? selectedSchoolId;
  String selectedSchoolName = 'Loading...';
  String userDisplayName = 'Student';

  bool initializing = true;
  late Future<void> initFuture;

  void init() {
    initFuture = _initInternal();
  }

  Future<void> _initInternal() async {
    final uid = _userService.currentUid;
    if (uid == null) {
      initializing = false;
      notifyListeners();
      return;
    }

    final userData = await _userService.ensureUserDoc(uid);
    userDisplayName = (userData['name'] as String?) ?? 'Student';

    final schoolId = userData['schoolId'] as String?;
    if (schoolId != null) {
      // resolve school name
      final doc = await FirebaseFirestore.instance
          .collection('schools')
          .doc(schoolId)
          .get();
      if (doc.exists) {
        selectedSchoolName =
            (doc.data()!['name'] as String?) ?? 'Select School';
        selectedSchoolId = schoolId;
      } else {
        selectedSchoolName = 'Select School';
      }
    } else {
      selectedSchoolName = 'Select School';
    }

    initializing = false;
    notifyListeners();
  }

  // School ops
  Future<List<Map<String, String>>> fetchSchools() =>
      _schoolService.fetchSchools();

  Future<void> setSchool(String schoolId, String schoolName) async {
    final uid = _userService.currentUid;
    if (uid != null) {
      await _userService.updateUserSchool(uid, schoolId);
    }
    selectedSchoolId = schoolId;
    selectedSchoolName = schoolName;
    notifyListeners();
  }

  Future<void> addSchoolAndSelect(String schoolName) async {
    final id = await _schoolService.addSchool(schoolName);
    await setSchool(id, schoolName);
  }

  // Tabs
  void setTab(ClubsTab tab) {
    if (activeTab != tab) {
      activeTab = tab;
      notifyListeners();
    }
  }

  // Filters
  void setSearch(String q) {
    searchQuery = q.toLowerCase();
    notifyListeners();
  }

  void setTag(String? tag) {
    selectedTag = tag;
    notifyListeners();
  }

  void setDay(String? day) {
    selectedDay = day;
    notifyListeners();
  }

  void setTimeRange(TimeOfDay? from, TimeOfDay? to) {
    fromTime = from;
    toTime = to;
    notifyListeners();
  }

  void clearAllFilters() {
    selectedTag = null;
    selectedDay = null;
    fromTime = null;
    toTime = null;
    notifyListeners();
  }

  // Stream
  Stream<QuerySnapshot> clubsStream() {
    print('clubsStream called: tab=$activeTab, schoolId=$selectedSchoolId');
    final uid = FirebaseAuth.instance.currentUser?.uid;
    print('Current UID: $uid');
    if (selectedSchoolId == null) {
      print('No school selected');
      return const Stream.empty();
    }
    if (activeTab == ClubsTab.myClubs && uid == null) {
      print('No user for myClubs');
      return const Stream.empty();
    }
    final createdBy = activeTab == ClubsTab.myClubs ? uid : null;
    print('Querying clubs for createdBy: $createdBy');
    return _clubService.watchClubs(
        schoolId: selectedSchoolId!, createdByUid: createdBy);
  }

  bool matchesFilters(Map<String, dynamic> data, BuildContext context) {
    // Name search
    final name = data['name']?.toString().toLowerCase() ?? '';
    if (!name.contains(searchQuery)) return false;

    // Tag filter
    if (selectedTag != null) {
      final tags = List<String>.from(data['tags'] ?? []);
      if (!tags.contains(selectedTag)) return false;
    }

    // Day filter
    if (selectedDay != null) {
      final fromDay = data['days']?['from'];
      final toDay = data['days']?['to'];
      if (selectedDay != fromDay && selectedDay != toDay) return false;
    }

    // Time filter (checks club start time within selected window)
    if (fromTime != null && toTime != null) {
      final fromStr = data['time']?['from']?.toString() ?? '';
      final parts = fromStr.split(':');
      if (parts.length < 2) return false;
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1].split(' ')[0]) ?? 0;
      final clubFrom = TimeOfDay(hour: hour, minute: minute);
      final clubMins = _toMinutes(clubFrom);
      if (clubMins < _toMinutes(fromTime!) || clubMins > _toMinutes(toTime!)) {
        return false;
      }
    }

    return true;
  }

  int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;
}
