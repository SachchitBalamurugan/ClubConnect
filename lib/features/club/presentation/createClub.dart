import 'package:bpa_2026_event_app/cores/consts/consts.dart';
import 'package:bpa_2026_event_app/cores/primary/primary_elevated_button.dart';
import 'package:bpa_2026_event_app/cores/primary/primary_textfield.dart';
import 'package:bpa_2026_event_app/features/club/club_model.dart';
import 'package:bpa_2026_event_app/features/club/club_service.dart';

class CreateClubFormScreen extends StatefulWidget {
  const CreateClubFormScreen({super.key});

  @override
  State<CreateClubFormScreen> createState() => _CreateClubFormScreenState();
}

class _CreateClubFormScreenState extends State<CreateClubFormScreen> {
  final _svc = ClubService();
  bool isSubmitting = false;

  // Controllers
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final prereqCtrl = TextEditingController();

  // State
  final days = const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  String? fromDay;
  String? toDay;
  TimeOfDay? fromTime;
  TimeOfDay? toTime;
  final availableTags = const ['STEM', 'Arts', 'Sports', 'Music', 'Community'];
  final selectedTags = <String>[];
  String? difficulty; // Easy/Medium/Hard
  bool noPrereq = false;
  String? selectedSchoolId;
  List<Map<String, String>> schools = [];

  @override
  void initState() {
    super.initState();
    _loadSchools();
  }

  Future<void> _loadSchools() async {
    final list = await _svc.fetchSchools();
    setState(() => schools = list);
  }

  Color _themeColor() =>
      Color(int.parse('FF${"#F15156".replaceAll('#', '')}', radix: 16));

  Future<void> _pickTime(bool isFrom) async {
    final t =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t != null) setState(() => isFrom ? fromTime = t : toTime = t);
  }

  bool get _isValid {
    return nameCtrl.text.trim().isNotEmpty &&
        fromDay != null &&
        toDay != null &&
        fromTime != null &&
        toTime != null &&
        descCtrl.text.trim().isNotEmpty &&
        selectedTags.isNotEmpty &&
        difficulty != null &&
        selectedSchoolId != null &&
        (noPrereq || prereqCtrl.text.trim().isNotEmpty);
  }

  Future<void> _submit() async {
    if (!_isValid) return;
    setState(() => isSubmitting = true);
    try {
      final createdBy = CreatedBy(uid: '', email: '');
      final model = ClubModel(
        id: '',
        name: nameCtrl.text.trim(),
        description: descCtrl.text.trim(),
        tags: List.of(selectedTags),
        days: Days(fromDay: fromDay!, toDay: toDay!),
        time: Time(
          fromTime: fromTime!.format(context),
          toTime: toTime!.format(context),
        ),
        createdBy: createdBy,
        difficulty: difficulty!,
        prerequisites: noPrereq ? 'None' : prereqCtrl.text.trim(),
        createdAt: DateTime.now(),
      );

      await _svc.createClub(schoolId: selectedSchoolId!, club: model);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Club created successfully')),
        );
        _resetForm();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Failed to create club'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  void _resetForm() {
    nameCtrl.clear();
    descCtrl.clear();
    prereqCtrl.clear();
    setState(() {
      fromDay = null;
      toDay = null;
      fromTime = null;
      toTime = null;
      selectedTags.clear();
      difficulty = null;
      noPrereq = false;
      selectedSchoolId = null;
    });
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    prereqCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Club'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          spacing: 10.0,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name
            PrimaryTextfield(
              textInputType: TextInputType.text,
              controller: nameCtrl,
              labelText: 'Club Name',
            ),
            // Days
            Row(spacing: 10.0, children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'From Day'),
                  items: days
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setState(() => fromDay = v),
                ),
              ),
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'To Day'),
                  items: days
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setState(() => toDay = v),
                ),
              ),
            ]),

            // Times
            Row(spacing: 10.0, children: [
              Expanded(
                child: ListTile(
                  title: Text(fromTime == null
                      ? 'Select From Time'
                      : fromTime!.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: () => _pickTime(true),
                ),
              ),
              Expanded(
                child: ListTile(
                  title: Text(toTime == null
                      ? 'Select To Time'
                      : toTime!.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: () => _pickTime(false),
                ),
              ),
            ]),

            // Description

            PrimaryTextfield(
              textInputType: TextInputType.text,
              controller: descCtrl,
              labelText: 'Description',
            ),

            // Tags
            const Text('Tags'),
            Column(
              children: availableTags.map((t) {
                final selected = selectedTags.contains(t);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(t),
                  value: selected,
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        if (!selectedTags.contains(t)) selectedTags.add(t);
                      } else {
                        selectedTags.remove(t);
                      }
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                );
              }).toList(),
            ),

            // Difficulty
            const Text('Difficulty'),
            Column(
              children: [
                RadioListTile<String>(
                  title: const Text('Easy'),
                  value: 'Easy',
                  groupValue: difficulty,
                  onChanged: (v) => setState(() => difficulty = v),
                ),
                RadioListTile<String>(
                  title: const Text('Medium'),
                  value: 'Medium',
                  groupValue: difficulty,
                  onChanged: (v) => setState(() => difficulty = v),
                ),
                RadioListTile<String>(
                  title: const Text('Hard'),
                  value: 'Hard',
                  groupValue: difficulty,
                  onChanged: (v) => setState(() => difficulty = v),
                ),
              ],
            ),

            // Prerequisites
            CheckboxListTile(
              title: const Text('No prerequisites'),
              value: noPrereq,
              onChanged: (v) {
                setState(() {
                  noPrereq = v ?? false;
                  if (noPrereq) prereqCtrl.clear();
                });
              },
            ),
            if (!noPrereq)
              PrimaryTextfield(
                textInputType: TextInputType.text,
                controller: prereqCtrl,
                labelText: 'Prerequisites',
              ),

            // School
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'School'),
              items: schools
                  .map((s) => DropdownMenuItem(
                        value: s['id'],
                        child: Text(s['name'] ?? ''),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => selectedSchoolId = v),
            ),

            PrimaryElevatedButton(
              buttonName: 'Create Club',
              onPressed: () {
                if (isSubmitting || !_isValid) return;
                _submit();
              },
            ),
          ],
        ),
      ),
    );
  }
}
