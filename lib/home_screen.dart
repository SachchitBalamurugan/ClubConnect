import 'package:bpa_2026_event_app/features/auth/presentation/login.dart';
import 'package:bpa_2026_event_app/features/club/presentation/createClub.dart';
import 'package:bpa_2026_event_app/features/club/presentation/inbox_screen.dart';
import 'package:bpa_2026_event_app/features/profile/rankings_screen.dart';
import 'package:bpa_2026_event_app/notification_screen.dart';
import 'cores/consts/consts.dart';
import 'features/club/presentation/club_details.dart';
import 'features/club/viewmodels/clubs_view_model.dart';
import 'features/club/club_service.dart';
import 'features/auth/user_service.dart';
import 'features/school/school_service.dart';
import 'features/event/event_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const LinearGradient appGradient = LinearGradient(
    colors: [
      Color(0xFFF15156),
      Color(0xFFFFA444),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

Future<List<EventRecord>> _fetchJoinedEvents() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  print('DEBUG: Current user uid: $uid');
  if (uid == null) return [];

  final List<EventRecord> joinedEvents = [];

  // 1. Top-level clubs
  final clubsQuery = await FirebaseFirestore.instance.collection('clubs').get();
  print('DEBUG: [Top-level] Total clubs found: ${clubsQuery.docs.length}');
  for (final clubDoc in clubsQuery.docs) {
    final clubRef = clubDoc.reference;
    final eventsSnap = await clubRef.collection('events').get();
    print(
        'DEBUG: [Top-level] Club: ${clubRef.path} has ${eventsSnap.docs.length} events');
    for (final eventDoc in eventsSnap.docs) {
      final data = eventDoc.data();
      final attendees = List<String>.from(data['attendees'] ?? []);
      print(
          'DEBUG: [Top-level] Event: ${data['title']} | Attendees: $attendees');
      if (attendees.contains(uid)) {
        // Format date
        String dateStr = '';
        if (data['dateTime'] != null) {
          final ts = data['dateTime'];
          if (ts is Timestamp) {
            final dt = ts.toDate();
            dateStr =
                '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
          } else {
            dateStr = ts.toString();
          }
        }
        print('DEBUG: [Top-level] User joined event: ${data['title']}');
        joinedEvents.add(
          EventRecord(
            name: data['title'] ?? '',
            description: data['description'] ?? '',
            date: dateStr,
            location: data['location'] ?? '',
            type: data['eventType'] ?? '',
            note: data['notes'] ?? '',
            status: data['status'] ?? '',
          ),
        );
      }
    }
  }

  // 2. Nested clubs under schools
  final schoolsQuery =
      await FirebaseFirestore.instance.collection('schools').get();
  print('DEBUG: [Schools] Total schools found: ${schoolsQuery.docs.length}');
  for (final schoolDoc in schoolsQuery.docs) {
    final schoolRef = schoolDoc.reference;
    final nestedClubsSnap = await schoolRef.collection('clubs').get();
    print(
        'DEBUG: [Schools] School: ${schoolRef.path} has ${nestedClubsSnap.docs.length} clubs');
    for (final clubDoc in nestedClubsSnap.docs) {
      final clubRef = clubDoc.reference;
      final eventsSnap = await clubRef.collection('events').get();
      print(
          'DEBUG: [Schools] Club: ${clubRef.path} has ${eventsSnap.docs.length} events');
      for (final eventDoc in eventsSnap.docs) {
        final data = eventDoc.data();
        final attendees = List<String>.from(data['attendees'] ?? []);
        print(
            'DEBUG: [Schools] Event: ${data['title']} | Attendees: $attendees');
        if (attendees.contains(uid)) {
          // Format date
          String dateStr = '';
          if (data['dateTime'] != null) {
            final ts = data['dateTime'];
            if (ts is Timestamp) {
              final dt = ts.toDate();
              dateStr =
                  '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
            } else {
              dateStr = ts.toString();
            }
          }
          print('DEBUG: [Schools] User joined event: ${data['title']}');
          joinedEvents.add(
            EventRecord(
              name: data['title'] ?? '',
              description: data['description'] ?? '',
              date: dateStr,
              location: data['location'] ?? '',
              type: data['eventType'] ?? '',
              note: data['notes'] ?? '',
              status: data['status'] ?? '',
            ),
          );
        }
      }
    }
  }

  print('DEBUG: Total joined events found: ${joinedEvents.length}');
  // Sort by date descending (most recent first)
  joinedEvents.sort((a, b) => b.date.compareTo(a.date));
  return joinedEvents;
}

class _HomeScreenState extends State<HomeScreen> {
  late final ClubsViewModel vm =
      ClubsViewModel(UserService(), ClubService(), SchoolService());

  Set<String> favoriteClubIds = {};
  int _unreadNotifications = 0;

  @override
  void initState() {
    super.initState();
    vm.init();
    _loadFavorites();
    _fetchUnreadNotifications();
  }

  Future<void> _fetchUnreadNotifications() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .get();

    setState(() {
      _unreadNotifications = snapshot.docs.length;
    });
  }

  Future<void> _loadFavorites() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final favs = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .get();
    setState(() {
      favoriteClubIds = favs.docs.map((doc) => doc.id).toSet();
    });
  }

  Future<void> _toggleFavorite(String clubId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(clubId);

    if (favoriteClubIds.contains(clubId)) {
      await favRef.delete();
      setState(() {
        favoriteClubIds.remove(clubId);
      });
    } else {
      await favRef.set({'clubId': clubId});
      setState(() {
        favoriteClubIds.add(clubId);
      });
    }
  }

  Widget _activeFiltersRow() {
    final hasFilters =
        vm.selectedTag != null || vm.selectedDay != null || vm.fromTime != null;

    if (!hasFilters) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (vm.selectedTag != null)
                  _filterChip(
                    label: vm.selectedTag!,
                    onRemove: () => vm.setTag(null),
                  ),
                if (vm.selectedDay != null)
                  _filterChip(
                    label: vm.selectedDay!,
                    onRemove: () => vm.setDay(null),
                  ),
                if (vm.fromTime != null && vm.toTime != null)
                  _filterChip(
                    label:
                        "${vm.fromTime!.format(context)} – ${vm.toTime!.format(context)}",
                    onRemove: () => vm.setTimeRange(null, null),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: vm.clearAllFilters,
            child: const Text(
              "Clear all",
              style: TextStyle(
                color: Color(0xFFF15156),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required VoidCallback onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF15156)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFF15156),
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close,
              size: 14,
              color: Color(0xFFF15156),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabItem(String text, ClubsTab tab) {
    final isActive = vm.activeTab == tab;

    return GestureDetector(
      onTap: () => vm.setTab(tab),
      child: Text(
        text,
        style: TextStyle(
          color: isActive ? const Color(0xFFF15156) : Colors.grey,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          fontSize: 16,
        ),
      ),
    );
  }

  void _openSchoolPicker(BuildContext context) async {
    final List<Map<String, String>> schools = await vm.fetchSchools();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _SchoolPickerSheet(
          schools: schools,
          onSelect: (schoolId, schoolName) async {
            await vm.setSchool(schoolId, schoolName);
            Navigator.pop(context);
          },
          onAddSchool: (schoolName) async {
            await vm.addSchoolAndSelect(schoolName);
            Navigator.pop(context);
          },
        );
      },
    );
  }

 


  Stream<QuerySnapshot> clubsStream() => vm.clubsStream();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: vm.initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Error: ${snapshot.error}")),
          );
        }

        return AnimatedBuilder(
          animation: vm,
          builder: (_, __) => _buildUI(context, vm.userDisplayName),
        );
      },
    );
  }

  Widget _buildUI(BuildContext context, String name) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: Column(
          children: [
            const Text(
              "Welcome Back",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              name,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              final logOut = UserService();
              logOut.signOut();
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LoginPage()));
            },
            icon: const Icon(Icons.logout),
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () async {
                  setState(() {
                    _unreadNotifications = 0;
                  });
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotificationsScreen(),
                    ),
                  );
                },
              ),
              if (_unreadNotifications > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Center(
                      child: Text(
                        '$_unreadNotifications',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFFF15156),
              ),
              child: Text('Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.leaderboard),
              title: const Text('Rankings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RankingsScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_note),
              title: const Text('Event Record'),
              onTap: () async {
                Navigator.pop(context);
                final events = await _fetchJoinedEvents();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventHistoryScreen(events: events),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Messages'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InboxScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              /// HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => _openSchoolPicker(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: HomeScreen.appGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Text(
                            vm.selectedSchoolName,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.keyboard_arrow_down,
                              color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              /// SEARCH
              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: "Search Clubs",
                          border: InputBorder.none,
                        ),
                        onChanged: vm.setSearch,
                      ),
                    ),
                    const Icon(Icons.search, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              /// FILTERS
              Row(
                children: [
                  filterChip(context, "Type", () => showTypeFilter(context)),
                  const SizedBox(width: 10),
                  filterChip(context, "Time", () => showSizeFilter(context)),
                  const SizedBox(width: 10),
                  filterChip(
                      context, "Schedule", () => showScheduleFilter(context)),
                ],
              ),
              _activeFiltersRow(),

              const SizedBox(height: 16),

              /// CREATE CLUB
              Material(
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CreateClubFormScreen()),
                    );
                  },
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: HomeScreen.appGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text(
                        "Create Club  +",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              /// TABS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _tabItem("Explore", ClubsTab.explore),
                  _tabItem("My Clubs", ClubsTab.myClubs),
                  _tabItem("Favorites", ClubsTab.favorites),
                ],
              ),
              const SizedBox(height: 16),

              /// CLUB LIST
              Expanded(
                child: vm.selectedSchoolId == null ||
                        (vm.activeTab == ClubsTab.myClubs &&
                            UserService().currentUid == null)
                    ? const Center(child: CircularProgressIndicator())
                    : StreamBuilder<QuerySnapshot>(
                        stream: clubsStream(),
                        builder: (context, snapshot) {
                          print("Snapshot state: ${snapshot.connectionState}");
                          print(
                              "Has data: ${snapshot.hasData}, docs: ${snapshot.data?.docs.length ?? 0}");
                          if (snapshot.hasData) {
                            for (var doc in snapshot.data!.docs) {
                              print("Club doc: ${doc.data()}");
                            }
                          }

                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            final message = vm.activeTab == ClubsTab.myClubs
                                ? "You haven’t created any clubs yet"
                                : vm.activeTab == ClubsTab.favorites
                                    ? "No favorite clubs yet"
                                    : "No clubs found";

                            return Center(child: Text(message));
                          }

                          final clubs = snapshot.data!.docs.where((doc) {
                            final matches = vm.matchesFilters(
                                doc.data() as Map<String, dynamic>, context);
                            if (vm.activeTab == ClubsTab.favorites) {
                              return matches &&
                                  favoriteClubIds.contains(doc.id);
                            }
                            return matches;
                          }).toList();

                          return clubs.isEmpty
                              ? Center(
                                  child: Text(
                                    vm.activeTab == ClubsTab.myClubs
                                        ? "You haven’t created any clubs yet"
                                        : vm.activeTab == ClubsTab.favorites
                                            ? "No favorite clubs yet"
                                            : "No clubs found",
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: clubs.length,
                                  itemBuilder: (_, i) {
                                    final club = clubs[i];
                                    final data =
                                        club.data() as Map<String, dynamic>;

                                    final days =
                                        "${data['days']['from']} - ${data['days']['to']}";
                                    final time =
                                        "${data['time']['from']} - ${data['time']['to']}";

                                    return ClubCard(
                                      name: data['name'],
                                      difficulty: data['difficulty'],
                                      days: days,
                                      time: time,
                                      tags: data['tags'] ?? [],
                                      isFavorite:
                                          favoriteClubIds.contains(club.id),
                                      onFavoriteToggle: () =>
                                          _toggleFavorite(club.id),
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ClubDetailScreen(
                                              schoolId: vm.selectedSchoolId!,
                                              clubId: club.id,
                                            ),
                                          ),
                                        );
                                        await _loadFavorites(); 
                                        setState(() {});
                                      },
                                    );
                                  },
                                );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ===================== FILTERS =====================
  static Widget filterChip(
      BuildContext context, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(text, style: const TextStyle(color: Colors.grey)),
            const SizedBox(width: 6),
            const Icon(Icons.filter_list, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void showTypeFilter(BuildContext context) {
    final tags = ["Arts", "STEM", "Sports", "Academic", "Service"];

    showModalBottomSheet(
      context: context,
      builder: (_) => ListView(
        children: tags.map((tag) {
          return ListTile(
            title: Text(tag),
            onTap: () {
              vm.setTag(tag);
              Navigator.pop(context);
            },
          );
        }).toList()
          ..add(
            ListTile(
              title: const Text("Clear"),
              onTap: () {
                vm.setTag(null);
                Navigator.pop(context);
              },
            ),
          ),
      ),
    );
  }

  void showSizeFilter(BuildContext context) async {
    final start = await showTimePicker(
      context: context,
      initialTime: vm.fromTime ?? TimeOfDay.now(),
    );

    if (start == null) return;

    final end = await showTimePicker(
      context: context,
      initialTime: vm.toTime ?? start,
    );

    if (end == null) return;

    vm.setTimeRange(start, end);
  }

  void showScheduleFilter(BuildContext context) {
    final days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"];

    showModalBottomSheet(
      context: context,
      builder: (_) => ListView(
        children: days.map((day) {
          return ListTile(
            title: Text(day),
            onTap: () {
              vm.setDay(day);
              Navigator.pop(context);
            },
          );
        }).toList()
          ..add(
            ListTile(
              title: const Text("Clear"),
              onTap: () {
                vm.setDay(null);
                Navigator.pop(context);
              },
            ),
          ),
      ),
    );
  }
}

/// ===================== CLUB CARD =====================
class ClubCard extends StatelessWidget {
  final String name;
  final String difficulty;
  final String days;
  final String time;
  final List tags;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const ClubCard({
    super.key,
    required this.name,
    required this.difficulty,
    required this.days,
    required this.time,
    required this.tags,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            color: Color(0xFFF15156),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
               
                    ],
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(icon: Icons.calendar_today, text: days),
                  _InfoRow(icon: Icons.access_time, text: time),
                  _InfoRow(
                    icon: Icons.label,
                    text: tags.join(", "),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF15156),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                difficulty,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

/// ===================== SCHOOL PICKER =====================
class _SchoolPickerSheet extends StatefulWidget {
  final List<Map<String, String>> schools;
  final Function(String schoolId, String schoolName) onSelect;
  final Function(String schoolName) onAddSchool;

  const _SchoolPickerSheet({
    required this.schools,
    required this.onSelect,
    required this.onAddSchool,
  });

  @override
  State<_SchoolPickerSheet> createState() => _SchoolPickerSheetState();
}

class _SchoolPickerSheetState extends State<_SchoolPickerSheet> {
  String query = "";
  final TextEditingController addController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final filtered = widget.schools.where((school) {
      final name = school['name']?.toLowerCase() ?? '';
      return name.contains(query.toLowerCase());
    }).toList();

    final height = MediaQuery.of(context).size.height * 0.6;

    return Padding(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: "Search school...",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final school = filtered[i];
                  return ListTile(
                    title: Text(school['name'] ?? ''),
                    onTap: () => widget.onSelect(
                        school['id'] ?? '', school['name'] ?? ''),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addController,
              decoration: InputDecoration(
                hintText: "Add new school...",
                prefixIcon: const Icon(Icons.add),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: () {
                    final name = addController.text.trim();
                    if (name.isNotEmpty) {
                      widget.onAddSchool(name);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
