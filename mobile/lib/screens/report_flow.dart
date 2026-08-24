import 'dart:convert';
import 'dart:io' show File;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../services/api_client.dart';
import '../services/case_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'case_details_screen.dart';
import 'dashboards.dart';

class MissingReportDraft {
  MissingReportDraft({
    required this.name,
    required this.age,
    required this.description,
    required this.lastSeenTime,
    required this.location,
    this.memberId,
    this.gender,
    this.relationship,
    this.emergencyContact,
    this.latitude,
    this.longitude,
  });

  String name;
  String age;
  String description;
  String lastSeenTime;
  String location;
  String? memberId;
  String? gender;
  String? relationship;
  String? emergencyContact;
  double? latitude;
  double? longitude;
}

class MissingDetailsScreen extends StatefulWidget {
  const MissingDetailsScreen({
    super.key,
    this.isFamily = true,
    this.members = const [],
    this.preselectedMember,
    this.onMemberAdded,
    this.onReportSubmitted,
  });

  final bool isFamily;
  final List<FamilyMember> members;
  final FamilyMember? preselectedMember;
  final ValueChanged<FamilyMember>? onMemberAdded;
  final ValueChanged<CaseRecord>? onReportSubmitted;

  @override
  State<MissingDetailsScreen> createState() => _MissingDetailsScreenState();
}

class _MissingDetailsScreenState extends State<MissingDetailsScreen> {
  late final List<FamilyMember> _currentMembers = [...widget.members];
  FamilyMember? _selectedMember;

  final age = TextEditingController();
  final description = TextEditingController();
  final time = TextEditingController();
  final emergencyContact = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.preselectedMember != null) {
      _selectedMember = widget.preselectedMember;
    } else if (_currentMembers.isNotEmpty) {
      _selectedMember = _currentMembers.first;
    }
    _syncSelectedMemberDetails();
  }

  void _syncSelectedMemberDetails() {
    if (_selectedMember != null) {
      if (_selectedMember!.age != null) {
        age.text = _selectedMember!.age.toString();
      }
      if (_selectedMember!.phone != null &&
          _selectedMember!.phone!.isNotEmpty &&
          emergencyContact.text.isEmpty) {
        emergencyContact.text = _selectedMember!.phone!;
      }
    }
  }

  @override
  void dispose() {
    age.dispose();
    description.dispose();
    time.dispose();
    emergencyContact.dispose();
    super.dispose();
  }

  Future<void> _chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selected != null && mounted) {
      setState(() => time.text = selected.format(context));
    }
  }

  Future<void> _addNewMember() async {
    final controller = TextEditingController();
    final ageController = TextEditingController();
    final relationshipController = TextEditingController();

    final result = await showDialog<FamilyMember>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.tr('addFamilyMember')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: context.l10n.tr('memberName'),
                  hintText: context.l10n.tr('missingNameHint'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.l10n.tr('age'),
                  hintText: context.l10n.tr('approximateAge'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: relationshipController,
                decoration: InputDecoration(
                  labelText: context.l10n.tr('personalDetails'),
                  hintText: 'e.g. Son, Daughter, Mother, Father',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              final parsedAge = int.tryParse(ageController.text.trim());
              final relation = relationshipController.text.trim();
              final member = FamilyMember(
                name: name,
                age: parsedAge,
                relationship: relation.isEmpty ? null : relation,
                id: 'MEM-${DateTime.now().millisecondsSinceEpoch % 10000}',
              );
              Navigator.pop(dialogContext, member);
            },
            child: Text(context.l10n.tr('add')),
          ),
        ],
      ),
    );

    controller.dispose();
    ageController.dispose();
    relationshipController.dispose();

    if (result != null && mounted) {
      setState(() {
        _currentMembers.add(result);
        _selectedMember = result;
        _syncSelectedMemberDetails();
      });
      widget.onMemberAdded?.call(result);
    }
  }

  void _continue() {
    if (_selectedMember == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('selectFamilyMemberSubtitle'))),
      );
      return;
    }
    if (time.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('completeRequiredFields'))),
      );
      return;
    }

    final draft = MissingReportDraft(
      name: _selectedMember!.name,
      age: age.text.trim().isNotEmpty
          ? age.text.trim()
          : (_selectedMember!.age?.toString() ?? ''),
      description: description.text.trim(),
      lastSeenTime: time.text.trim(),
      location: '',
      memberId: _selectedMember!.id ?? _selectedMember!.name,
      relationship: _selectedMember!.relationship,
      emergencyContact: emergencyContact.text.trim(),
    );

    openScreen(
      context,
      LastSeenLocationScreen(
        draft: draft,
        onReportSubmitted: widget.onReportSubmitted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'reportMissingPerson',
            subtitle: 'missingDetailsSubtitle',
            badge: StatusPill('stepOneOfThree'),
          ),
          const SizedBox(height: 16),
          SurfaceCard(
            color: AppColors.orangeSoft,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  color: AppColors.orange,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.tr('onlyFamilyCanReportNotice'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          if (_currentMembers.isEmpty) ...[
            SurfaceCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Column(
                  children: [
                    const Icon(
                      Icons.group_off_outlined,
                      size: 44,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.tr('noMembersToReport'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      strings.tr('noMembersToReportSubtitle'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'addFamilyMember',
                      icon: Icons.person_add_alt_1_rounded,
                      onPressed: _addNewMember,
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  strings.tr('selectFamilyMember'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: _addNewMember,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(strings.tr('add')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              strings.tr('selectFamilyMemberSubtitle'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  for (final member in _currentMembers) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        selected: _selectedMember?.name == member.name,
                        showCheckmark: true,
                        checkmarkColor: Colors.white,
                        avatar: CircleAvatar(
                          backgroundColor:
                              _selectedMember?.name == member.name
                                  ? Colors.white.withValues(alpha: 0.25)
                                  : AppColors.orangeSoft,
                          child: Icon(
                            Icons.person_rounded,
                            size: 16,
                            color:
                                _selectedMember?.name == member.name
                                    ? Colors.white
                                    : AppColors.orange,
                          ),
                        ),
                        label: Text(
                          member.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color:
                                _selectedMember?.name == member.name
                                    ? Colors.white
                                    : AppColors.ink,
                          ),
                        ),
                        selectedColor: AppColors.orange,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color:
                              _selectedMember?.name == member.name
                                  ? AppColors.orange
                                  : AppColors.border,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedMember = member;
                              _syncSelectedMemberDetails();
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (_selectedMember != null) ...[
              SurfaceCard(
                color: AppColors.blueSoft,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.navy,
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedMember!.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              if (_selectedMember!.relationship != null &&
                                  _selectedMember!.relationship!.isNotEmpty)
                                _selectedMember!.relationship,
                              if (_selectedMember!.age != null)
                                '${_selectedMember!.age} yrs',
                              strings.tr('registeredFamilyMember'),
                            ].join(' • '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const StatusPill(
                      'family',
                      color: AppColors.navy,
                      background: Colors.white,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],
            LabeledField(
              label: 'age',
              controller: age,
              hint: 'approximateAge',
              keyboardType: TextInputType.number,
              icon: Icons.cake_outlined,
            ),
            const SizedBox(height: 15),
            LabeledField(
              label: 'lastSeenTime',
              controller: time,
              hint: 'selectTime',
              readOnly: true,
              onTap: _chooseTime,
              icon: Icons.schedule_rounded,
            ),
            const SizedBox(height: 15),
            LabeledField(
              label: 'emergencyContact',
              controller: emergencyContact,
              hint: 'emergencyContact',
              keyboardType: TextInputType.phone,
              icon: Icons.phone_outlined,
            ),
            const SizedBox(height: 15),
            LabeledField(
              label: 'identifyingDetails',
              controller: description,
              hint: 'identifyingDetailsHint',
              maxLines: 3,
            ),
            const SizedBox(height: 28),
            PrimaryButton(label: 'continueToLocation', onPressed: _continue),
          ],
        ],
      ),
    );
  }
}

class LastSeenLocationScreen extends StatefulWidget {
  const LastSeenLocationScreen({
    required this.draft,
    this.isFamily = true,
    super.key,
    this.onReportSubmitted,
  });

  final MissingReportDraft draft;
  final bool isFamily;
  final ValueChanged<CaseRecord>? onReportSubmitted;

  @override
  State<LastSeenLocationScreen> createState() => _LastSeenLocationScreenState();
}

class _LastSeenLocationScreenState extends State<LastSeenLocationScreen> {
  LatLng? selectedPoint;

  void _review() {
    final point = selectedPoint;
    if (point == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('selectLocationFirst'))),
      );
      return;
    }
    widget.draft.location =
        '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
    widget.draft.latitude = point.latitude;
    widget.draft.longitude = point.longitude;
    openScreen(
      context,
      ReviewReportScreen(
        draft: widget.draft,
        isFamily: widget.isFamily,
        onReportSubmitted: widget.onReportSubmitted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location =
        selectedPoint == null
            ? context.l10n.tr('noLocationSelected')
            : '${selectedPoint!.latitude.toStringAsFixed(5)}, ${selectedPoint!.longitude.toStringAsFixed(5)}';

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'lastSeenLocation',
            subtitle: 'pinLocationSubtitle',
            badge: StatusPill('stepTwoOfThree'),
          ),
          const SizedBox(height: 28),
          MapCanvas(
            height: 320,
            onPositionSelected:
                (point) => setState(() => selectedPoint = point),
          ),
          const SizedBox(height: 18),
          SurfaceCard(
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, color: AppColors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(label: 'reviewReport', onPressed: _review),
        ],
      ),
    );
  }
}

class ReviewReportScreen extends StatelessWidget {
  const ReviewReportScreen({
    required this.draft,
    this.isFamily = true,
    super.key,
    this.onReportSubmitted,
  });

  final MissingReportDraft draft;
  final bool isFamily;
  final ValueChanged<CaseRecord>? onReportSubmitted;

  @override
  Widget build(BuildContext context) {
    final generatedCaseId =
        'MISS-${DateTime.now().millisecondsSinceEpoch % 100000}';

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'reviewYourReport',
            subtitle: 'reviewReportSubtitle',
            badge: StatusPill('stepThreeOfThree'),
          ),
          const SizedBox(height: 28),
          SurfaceCard(
            child: Column(
              children: [
                _ReviewRow(labelKey: 'fullName', value: draft.name),
                const Divider(height: 26),
                _ReviewRow(
                  labelKey: 'age',
                  value:
                      draft.age.isEmpty
                          ? context.l10n.tr('notProvided')
                          : draft.age,
                ),
                if (draft.relationship != null &&
                    draft.relationship!.isNotEmpty) ...[
                  const Divider(height: 26),
                  _ReviewRow(
                    labelKey: 'personalDetails',
                    value: draft.relationship!,
                  ),
                ],
                const Divider(height: 26),
                _ReviewRow(labelKey: 'lastSeenLocation', value: draft.location),
                const Divider(height: 26),
                _ReviewRow(labelKey: 'lastSeenTime', value: draft.lastSeenTime),
                if (draft.emergencyContact != null &&
                    draft.emergencyContact!.isNotEmpty) ...[
                  const Divider(height: 26),
                  _ReviewRow(
                    labelKey: 'emergencyContact',
                    value: draft.emergencyContact!,
                  ),
                ],
                const Divider(height: 26),
                _ReviewRow(
                  labelKey: 'identifyingDetails',
                  value:
                      draft.description.isEmpty
                          ? context.l10n.tr('notProvided')
                          : draft.description,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SurfaceCard(
            color: AppColors.blueSoft,
            child: _LocalizedReportText('submissionNotice'),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'submitMissingReport',
            icon: Icons.campaign_rounded,
            onPressed: () {
              final newCase = CaseRecord(
                id: generatedCaseId,
                name: draft.name,
                status: 'missing',
                age: draft.age,
                gender: draft.gender,
                relationship: draft.relationship,
                location: draft.location,
                latitude: draft.latitude ?? 30.2664,
                longitude: draft.longitude ?? 78.0435,
                lastSeenTime: draft.lastSeenTime,
                emergencyContact: draft.emergencyContact,
                description: draft.description,
                memberId: draft.memberId,
                isMyReport: true,
                createdAt: DateTime.now(),
                detail:
                    '${draft.location} • ${draft.lastSeenTime}${draft.description.isNotEmpty ? ' • ${draft.description}' : ''}',
              );
              CaseService.instance.addCase(newCase);
              onReportSubmitted?.call(newCase);
              openScreen(
                context,
                CaseCreatedScreen(
                  draft: draft,
                  caseId: generatedCaseId,
                  createdCase: newCase,
                  isFamily: isFamily,
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'editDetails',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );

    if (success && mounted) {
      openScreen(
        context,
        CaseCreatedScreen(draft: widget.draft, isFamily: widget.isFamily),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('reportSubmissionFailed'))),
      );
    }
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.labelKey, required this.value});
  final String labelKey;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 110,
        child: Text(
          context.l10n.tr(labelKey),
          style: Theme.of(context).textTheme.bodySmall,
        ),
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

class CaseCreatedScreen extends StatelessWidget {
  const CaseCreatedScreen({
    required this.draft,
    super.key,
    this.isFamily = true,
    this.foundReport = false,
    this.caseId,
    this.createdCase,
  });

  final MissingReportDraft draft;
  final bool isFamily;
  final bool foundReport;
  final String? caseId;
  final CaseRecord? createdCase;

  @override
  Widget build(BuildContext context) => KumbhPage(
    child: Column(
      children: [
        const SizedBox(height: 44),
        const Icon(
          Icons.check_circle_rounded,
          color: AppColors.green,
          size: 78,
        ),
        const SizedBox(height: 22),
        Text(
          context.l10n.tr(
            foundReport ? 'foundReportSubmitted' : 'reportSubmitted',
          ),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.tr('reportSubmittedMessage'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (caseId != null && caseId!.isNotEmpty) ...[
                Text(
                  context.l10n.tr('caseId'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(caseId!, style: Theme.of(context).textTheme.titleLarge),
                const Divider(height: 26),
              ],
              Text(
                context.l10n.tr(foundReport ? 'foundPerson' : 'missingPerson'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(draft.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 18),
              Text(
                context.l10n.tr(
                  foundReport ? 'foundLocation' : 'lastSeenLocation',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                draft.location,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'trackThisCase',
          onPressed: () {
            if (createdCase != null) {
              openScreen(
                context,
                CaseDetailsScreen(caseRecord: createdCase!),
              );
            } else {
              openScreen(context, const CasesScreen(searchMode: false));
            }
          },
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: isFamily ? 'backToFamily' : 'backToDashboard',
          onPressed:
              () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder:
                      (_) =>
                          isFamily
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

class FoundPersonScreen extends StatefulWidget {
  const FoundPersonScreen({
    super.key,
    this.initialName,
    this.initialAge,
    this.initialDescription,
    this.initialPhotoUrl,
    this.matchedMissingReportId,
    this.similarityScore,
  });

  final String? initialName;
  final String? initialAge;
  final String? initialDescription;
  final String? initialPhotoUrl;
  final String? matchedMissingReportId;
  final double? similarityScore;

  @override
  State<FoundPersonScreen> createState() => _FoundPersonScreenState();
}

class _FoundPersonScreenState extends State<FoundPersonScreen> {
  late final TextEditingController name;
  late final TextEditingController age;
  late final TextEditingController details;
  LatLng? location;
  String? _photoPath;
  String? _photoUrl;
  String? _matchedMissingReportId;
  double? _similarityScore;
  bool _isSearchingMatch = false;
  bool _isSubmitting = false;
  Map<String, dynamic>? _matchedCandidate;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.initialName ?? '');
    age = TextEditingController(text: widget.initialAge ?? '');
    details = TextEditingController(text: widget.initialDescription ?? '');
    _photoUrl = widget.initialPhotoUrl;
    _matchedMissingReportId = widget.matchedMissingReportId;
    _similarityScore = widget.similarityScore;
  }

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    details.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (image == null || !mounted) return;

    setState(() {
      _photoPath = image.path;
      _isSearchingMatch = true;
    });

    try {
      final uploadUrl = await ApiClient.uploadPhoto(image.path);
      if (uploadUrl != null) {
        _photoUrl = uploadUrl;
      }

      // If not already matched, search against active missing cases
      if (_matchedMissingReportId == null) {
        final uri = Uri.parse('${ApiClient.baseUrl}/matches/search-by-photo');
        final token = await ApiClient.getToken();
        final request = http.MultipartRequest('POST', uri);
        if (token != null) request.headers['Authorization'] = 'Bearer $token';
        request.files.add(await http.MultipartFile.fromPath('file', image.path));

        final streamed = await request.send().timeout(const Duration(seconds: 15));
        final resp = await http.Response.fromStream(streamed);
        if (resp.statusCode == 200 || resp.statusCode == 201) {
          final data = jsonDecode(resp.body);
          if (data['top_match'] != null && mounted) {
            final top = data['top_match'];
            setState(() {
              _matchedCandidate = top;
              _matchedMissingReportId = top['missing_report_id']?.toString();
              _similarityScore = (top['similarity_score'] as num?)?.toDouble();
              if (name.text.isEmpty && top['person_name'] != null) {
                name.text = top['person_name'].toString();
              }
              if (age.text.isEmpty && top['age'] != null) {
                age.text = top['age'].toString();
              }
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Photo match check error: $e');
    } finally {
      if (mounted) {
        setState(() => _isSearchingMatch = false);
      }
    }
  }

  void _showPhotoSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.tr('takeOrUploadPhoto'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.orange),
                title: Text(context.l10n.tr('takePhoto')),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.navy),
                title: Text(context.l10n.tr('chooseFromGallery')),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() async {
    if (_isSubmitting) return;

    if (name.text.trim().isEmpty || location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('completeFoundRequiredFields'))),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final point = location!;
    final generatedCaseId = 'FND-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final nowTime = TimeOfDay.now().format(context);
    final locationName = '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

    // Upload photo if not yet uploaded
    String? finalPhotoUrl = _photoUrl;
    if (finalPhotoUrl == null && _photoPath != null) {
      finalPhotoUrl = await ApiClient.uploadPhoto(_photoPath!);
    }

    // Call backend
    try {
      final body = {
        'person_name': name.text.trim(),
        if (int.tryParse(age.text.trim()) != null) 'approx_age': int.tryParse(age.text.trim()),
        'description': details.text.trim(),
        'found_latitude': point.latitude,
        'found_longitude': point.longitude,
        'found_location_name': locationName,
        'found_time': DateTime.now().toIso8601String(),
        if (finalPhotoUrl != null) 'photo_url': finalPhotoUrl,
        if (_matchedMissingReportId != null) 'matched_missing_report_id': _matchedMissingReportId,
        if (_similarityScore != null) 'similarity_score': _similarityScore,
      };
      await ApiClient.post('/found-reports', body: body);
    } catch (e) {
      debugPrint('Backend found report error: $e');
    }

    final draft = MissingReportDraft(
      name: name.text.trim(),
      age: age.text.trim(),
      description: details.text.trim(),
      lastSeenTime: nowTime,
      location: locationName,
      latitude: point.latitude,
      longitude: point.longitude,
    );

    final newFoundCase = CaseRecord(
      id: generatedCaseId,
      name: name.text.trim(),
      status: _matchedMissingReportId != null ? 'potential_match' : 'found',
      age: age.text.trim(),
      location: draft.location,
      latitude: point.latitude,
      longitude: point.longitude,
      lastSeenTime: nowTime,
      description: details.text.trim(),
      photoUrl: finalPhotoUrl ?? _photoPath,
      isMyReport: true,
      createdAt: DateTime.now(),
      detail: 'Found at ${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)} • $nowTime',
    );

    CaseService.instance.addCase(newFoundCase);

    if (mounted) {
      setState(() => _isSubmitting = false);
      openScreen(
        context,
        CaseCreatedScreen(
          draft: draft,
          caseId: generatedCaseId,
          createdCase: newFoundCase,
          isFamily: false,
          foundReport: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'foundSomeone',
            subtitle: 'foundReportSubtitle',
            badge: StatusPill('foundReport'),
          ),
          const SizedBox(height: 20),

          // Photo Upload & Match Card
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.tr('takeOrUploadPhoto'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _showPhotoSourceSheet,
                      icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                      label: Text(_photoPath != null ? strings.tr('edit') : strings.tr('add')),
                    ),
                  ],
                ),
                if (_photoPath != null) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_photoPath!),
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _isSearchingMatch
                            ? Row(
                                children: [
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      strings.tr('scanningFaces'),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              )
                            : _matchedCandidate != null || _matchedMissingReportId != null
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      StatusPill(
                                        '${_similarityScore?.toStringAsFixed(0) ?? 85}% ${strings.tr('matchConfidence')}',
                                        color: AppColors.green,
                                        background: AppColors.greenSoft,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        strings.tr('possibleMatchNotice'),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.orange,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    'Photo attached',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          if (_matchedCandidate != null) ...[
            const SizedBox(height: 14),
            SurfaceCard(
              color: AppColors.orangeSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, color: AppColors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          strings.tr('possibleMatchNotice'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Active missing case: ${_matchedCandidate!['person_name'] ?? ''} (${_matchedCandidate!['case_code'] ?? ''})',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),
          LabeledField(
            label: 'nameIfKnown',
            controller: name,
            hint: 'enterPersonName',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'approximateAge',
            controller: age,
            hint: 'ageHint',
            keyboardType: TextInputType.number,
            icon: Icons.cake_outlined,
          ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'identifyingDetails',
            controller: details,
            hint: 'identifyingDetailsHint',
            maxLines: 3,
          ),
          const SizedBox(height: 18),
          Text(
            context.l10n.tr('foundLocation'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          MapCanvas(
            height: 260,
            onPositionSelected: (point) => setState(() => location = point),
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.tr(
              location == null ? 'tapMapToSelect' : 'locationSelected',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'submitFoundReport',
            onPressed: _isSubmitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}

class _LocalizedReportText extends StatelessWidget {
  const _LocalizedReportText(this.keyName);
  final String keyName;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.tr(keyName),
    style: const TextStyle(color: AppColors.navy, fontSize: 12, height: 1.45),
  );
}

