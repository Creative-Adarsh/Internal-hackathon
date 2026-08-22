import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';

class MissingReportDraft {
  MissingReportDraft({
    required this.name,
    required this.age,
    required this.description,
    required this.lastSeenTime,
    required this.location,
  });

  String name;
  String age;
  String description;
  String lastSeenTime;
  String location;
}

class MissingDetailsScreen extends StatefulWidget {
  const MissingDetailsScreen({super.key, this.isFamily = false});

  final bool isFamily;

  @override
  State<MissingDetailsScreen> createState() => _MissingDetailsScreenState();
}

class _MissingDetailsScreenState extends State<MissingDetailsScreen> {
  late final TextEditingController name;
  late final TextEditingController age;
  late final TextEditingController description;
  final time = TextEditingController();

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.isFamily ? 'Sarla Devi' : '');
    age = TextEditingController(text: widget.isFamily ? '67' : '');
    description = TextEditingController(
      text: widget.isFamily ? 'Orange saree, brown shawl' : '',
    );
  }

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    description.dispose();
    time.dispose();
    super.dispose();
  }

  Future<void> chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selected != null && mounted) {
      setState(() => time.text = selected.format(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'Report missing person',
            subtitle: 'Add the clearest details you have right now.',
            badge: StatusPill('Step 1 of 3'),
          ),
          const SizedBox(height: 30),
          if (widget.isFamily) ...[
            const Text(
              'Family member',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: 'Sarla Devi',
              items:
                  const [
                        'Sarla Devi',
                        'Neha Sharma',
                        'Rohit Sharma',
                        'Aman Sharma',
                      ]
                      .map(
                        (person) => DropdownMenuItem(
                          value: person,
                          child: Text(person),
                        ),
                      )
                      .toList(),
              onChanged: (value) => name.text = value ?? name.text,
            ),
          ] else
            LabeledField(
              label: 'Full name',
              controller: name,
              hint: 'Enter missing person’s name',
              icon: Icons.person_outline_rounded,
            ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'Age',
            controller: age,
            hint: 'Approximate age',
            keyboardType: TextInputType.number,
            icon: Icons.cake_outlined,
          ),
          const SizedBox(height: 15),
          const _PhotoUploadCard(
            label: 'Recent photo',
            subtitle: 'Tap to add a clear face photo',
          ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'Last seen time',
            controller: time,
            hint: 'Select time',
            readOnly: true,
            onTap: chooseTime,
            icon: Icons.schedule_rounded,
          ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'Clothing / identifying detail',
            controller: description,
            hint: 'Clothes, bag, visible marks…',
            maxLines: 2,
          ),
          const SizedBox(height: 32),
          PrimaryButton(
            label: 'Continue to location',
            onPressed: () {
              final draft = MissingReportDraft(
                name: name.text.trim().isEmpty
                    ? 'Unknown person'
                    : name.text.trim(),
                age: age.text.trim(),
                description: description.text.trim(),
                lastSeenTime: time.text.trim().isEmpty
                    ? 'Around 10:20 AM'
                    : time.text.trim(),
                location: 'Sector 7, near Sangam Gate 3',
              );
              openScreen(
                context,
                LastSeenLocationScreen(draft: draft, isFamily: widget.isFamily),
              );
            },
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'You can edit these details before submitting.',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoUploadCard extends StatefulWidget {
  const _PhotoUploadCard({required this.label, required this.subtitle});

  final String label;
  final String subtitle;

  @override
  State<_PhotoUploadCard> createState() => _PhotoUploadCardState();
}

class _PhotoUploadCardState extends State<_PhotoUploadCard> {
  bool added = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: InkWell(
            onTap: () {
              setState(() => added = true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Photo attached for this frontend demo'),
                ),
              );
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Icon(
                    added
                        ? Icons.check_circle_rounded
                        : Icons.add_a_photo_outlined,
                    color: added ? AppColors.green : AppColors.orange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      added ? 'Photo attached' : widget.subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: added ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class LastSeenLocationScreen extends StatefulWidget {
  const LastSeenLocationScreen({
    required this.draft,
    required this.isFamily,
    super.key,
  });

  final MissingReportDraft draft;
  final bool isFamily;

  @override
  State<LastSeenLocationScreen> createState() => _LastSeenLocationScreenState();
}

class _LastSeenLocationScreenState extends State<LastSeenLocationScreen> {
  LatLng? selectedPoint;

  @override
  Widget build(BuildContext context) {
    final location = selectedPoint == null
        ? 'Sector 7, near Sangam Gate 3'
        : '${selectedPoint!.latitude.toStringAsFixed(5)}, ${selectedPoint!.longitude.toStringAsFixed(5)}';
    widget.draft.location = location;
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: 'Where was ${widget.draft.name.split(' ').first} last seen?',
            subtitle: 'Pin the location or choose a nearby landmark.',
            badge: const StatusPill('Step 2 of 3'),
          ),
          const SizedBox(height: 30),
          MapCanvas(
            height: 320,
            onPositionSelected: (point) =>
                setState(() => selectedPoint = point),
          ),
          const SizedBox(height: 18),
          SurfaceCard(
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, color: AppColors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Last seen ${widget.draft.lastSeenTime}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tap the map to move the last-seen pin.'),
                    ),
                  ),
                  icon: const Icon(
                    Icons.edit_location_alt_outlined,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 34),
          PrimaryButton(
            label: 'Review report',
            onPressed: () => openScreen(
              context,
              ReviewReportScreen(
                draft: widget.draft,
                isFamily: widget.isFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewReportScreen extends StatelessWidget {
  const ReviewReportScreen({
    required this.draft,
    required this.isFamily,
    super.key,
  });

  final MissingReportDraft draft;
  final bool isFamily;

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'Review your report',
            subtitle:
                'Check these details before alerting the Lost & Found team.',
            badge: StatusPill('Step 3 of 3'),
          ),
          const SizedBox(height: 28),
          SurfaceCard(
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.orangeSoft,
                      foregroundColor: AppColors.orange,
                      child: Text(
                        draft.name.substring(0, 1),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            draft.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            draft.age.isEmpty
                                ? 'Age not provided'
                                : 'Age ${draft.age}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const StatusPill('MISSING'),
                  ],
                ),
                const SizedBox(height: 22),
                _ReviewRow(label: 'Last seen', value: draft.location),
                const Divider(height: 26, color: AppColors.border),
                _ReviewRow(label: 'Time', value: draft.lastSeenTime),
                const Divider(height: 26, color: AppColors.border),
                _ReviewRow(
                  label: 'Identifying detail',
                  value: draft.description.isEmpty
                      ? 'Not provided'
                      : draft.description,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SurfaceCard(
            color: AppColors.blueSoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.navy,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Submitting immediately shares this case with nearby authorized Lost & Found teams.',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          PrimaryButton(
            label: 'Submit missing report',
            icon: Icons.campaign_rounded,
            onPressed: () => openScreen(
              context,
              CaseCreatedScreen(draft: draft, isFamily: isFamily),
            ),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Edit details',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class CaseCreatedScreen extends StatelessWidget {
  const CaseCreatedScreen({
    required this.draft,
    required this.isFamily,
    super.key,
    this.foundReport = false,
  });

  final MissingReportDraft draft;
  final bool isFamily;
  final bool foundReport;

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      scrollable: false,
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              color: AppColors.greenSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.green,
              size: 34,
            ),
          ),
          const SizedBox(height: 26),
          Text(
            foundReport ? 'Found report submitted' : 'Report submitted',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Our Lost & Found team can now view this case.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CASE ID',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            foundReport ? 'FOUND-2026-0441' : 'KC-2026-08341',
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(foundReport ? 'Under review' : 'Active'),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  foundReport ? 'Found person' : 'Missing person',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  draft.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  foundReport ? 'Found near' : 'Last seen',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  draft.location,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(
            label: 'Track this case',
            onPressed: () => openScreen(context, const CasesScreen()),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: isFamily ? 'Back to family' : 'Back to dashboard',
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => isFamily
                    ? const FamilyDashboard()
                    : const IndividualDashboard(),
              ),
              (_) => false,
            ),
          ),
        ],
      ),
    );
  }
}

class FoundPersonScreen extends StatefulWidget {
  const FoundPersonScreen({super.key});

  @override
  State<FoundPersonScreen> createState() => _FoundPersonScreenState();
}

class _FoundPersonScreenState extends State<FoundPersonScreen> {
  final name = TextEditingController();
  final age = TextEditingController();
  final details = TextEditingController();
  String location = 'Current location not captured';

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'I found someone',
            subtitle:
                'Share enough information for staff to compare active cases.',
            badge: StatusPill(
              'FOUND REPORT',
              color: AppColors.green,
              background: AppColors.greenSoft,
            ),
          ),
          const SizedBox(height: 28),
          const _PhotoUploadCard(
            label: 'Person photo',
            subtitle: 'Add a clear photo with permission',
          ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'Name, if known',
            controller: name,
            hint: 'Unknown person',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'Approximate age',
            controller: age,
            hint: 'e.g. 60',
            keyboardType: TextInputType.number,
            icon: Icons.cake_outlined,
          ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'Clothing and identifying details',
            controller: details,
            hint: 'Describe clothing, bag, marks…',
            maxLines: 3,
          ),
          const SizedBox(height: 15),
          ActionTile(
            icon: Icons.my_location_rounded,
            title: location,
            subtitle: 'Tap to capture your current location',
            iconColor: AppColors.green,
            iconBackground: AppColors.greenSoft,
            onTap: () => setState(() => location = 'Sector 8 assistance point'),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Submit found-person report',
            onPressed: () {
              final draft = MissingReportDraft(
                name: name.text.trim().isEmpty
                    ? 'Unknown person'
                    : name.text.trim(),
                age: age.text.trim(),
                description: details.text.trim(),
                lastSeenTime: 'Just now',
                location: location == 'Current location not captured'
                    ? 'Sector 8 assistance point'
                    : location,
              );
              openScreen(
                context,
                CaseCreatedScreen(
                  draft: draft,
                  isFamily: false,
                  foundReport: true,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
