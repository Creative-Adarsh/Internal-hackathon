import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/case_service.dart';
import '../services/location_service.dart';
import '../services/profile_services.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'case_details_screen.dart';
import 'onboarding.dart';
import 'profile_flow.dart';
import 'report_flow.dart';

class FamilyDashboard extends StatefulWidget {
  const FamilyDashboard({
    super.key,
    this.members = const [],
    this.cases = const [],
  });

  final List<FamilyMember> members;
  final List<CaseRecord> cases;

  @override
  State<FamilyDashboard> createState() => _FamilyDashboardState();
}

class _FamilyDashboardState extends State<FamilyDashboard> {
  int index = 0;
  late List<FamilyMember> _members = [...widget.members];

  @override
  void initState() {
    super.initState();
    CaseService.instance.syncFromBackend();
    _loadMembersFromDB();
  }

  Future<void> _loadMembersFromDB() async {
    try {
      final res = await ApiClient.get('/families/my-family');
      if (res.statusCode == 200 && res.body.isNotEmpty) {
        final data = jsonDecode(res.body);
        if (data != null && data['family_members'] != null) {
          final List<dynamic> membersJson = data['family_members'];
          final dbMembers = membersJson.map((m) => FamilyMember(
            id: m['id']?.toString(),
            name: m['full_name']?.toString() ?? '',
            age: m['age'] as int?,
            gender: m['gender']?.toString(),
            relationship: m['relationship']?.toString(),
            phone: m['phone']?.toString(),
            photoUrl: m['photo_url']?.toString(),
            detail: m['member_code']?.toString(),
          )).toList();
          if (mounted) {
            setState(() => _members = dbMembers);
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading family members: $e');
    }
  }

  void _handleMemberAdded(FamilyMember member) {
    setState(() => _members.add(member));
  }

  void _handleReportSubmitted(CaseRecord newCase) {
    CaseService.instance.addCase(newCase);
    setState(() {
      if (newCase.memberId != null) {
        _members = _members.map((m) {
          if (m.id == newCase.memberId || m.name == newCase.name) {
            return m.copyWith(isMissing: true);
          }
          return m;
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CaseService.instance.casesNotifier,
      builder: (context, _) {
        final familyCases = CaseService.instance.myReports;
        final pages = [
          _FamilyHome(
            members: _members,
            onMemberAdded: _handleMemberAdded,
            onReportSubmitted: _handleReportSubmitted,
          ),
          CasesContent(title: 'myFamilyCases', records: familyCases),
          const MapContent(title: 'familyMap'),
          const ProfileContent(roleKey: 'familyAccount'),
        ];
        return KumbhPage(
          bottomNavigationBar: DashboardBottomNav(
            index: index,
            onSelected: (value) => setState(() => index = value),
          ),
          child: pages[index],
        );
      },
    );
  }
}

class _FamilyHome extends StatelessWidget {
  const _FamilyHome({
    required this.members,
    this.onMemberAdded,
    this.onReportSubmitted,
  });

  final List<FamilyMember> members;
  final ValueChanged<FamilyMember>? onMemberAdded;
  final ValueChanged<CaseRecord>? onReportSubmitted;

  void _openMissingReport(BuildContext context, {FamilyMember? member}) {
    openScreen(
      context,
      MissingDetailsScreen(
        isFamily: true,
        members: members,
        preselectedMember: member,
        onMemberAdded: onMemberAdded,
        onReportSubmitted: onReportSubmitted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.tr('familyDashboard'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          strings.tr('familyDashboardSubtitle'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        SurfaceCard(
          color: AppColors.orangeSoft,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      strings.tr('someoneMissing'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                strings.tr('createReportPrompt'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                strings.tr('onlyFamilyCanReportNotice'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'reportMissingPerson',
                icon: Icons.person_search_rounded,
                onPressed: () => _openMissingReport(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              strings.tr('familyMembers'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton.icon(
              onPressed: () => openScreen(
                context,
                MembersScreen(
                  initialMembers: members,
                  onMemberAdded: onMemberAdded,
                  onReportMissing: (member) =>
                      _openMissingReport(context, member: member),
                ),
              ),
              icon: const Icon(Icons.manage_accounts_outlined, size: 16),
              label: Text(strings.tr('manageMembers')),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (members.isEmpty)
          const EmptyState(
            title: 'noFamilyMembers',
            message: 'familyMembersEmptyMessage',
            icon: Icons.group_outlined,
          )
        else
          for (final member in members) ...[
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: member.isMissing
                        ? AppColors.redSoft
                        : AppColors.blueSoft,
                    backgroundImage: member.photoUrl != null && member.photoUrl!.isNotEmpty
                        ? NetworkImage(ApiClient.resolveUrl(member.photoUrl))
                        : null,
                    child: (member.photoUrl == null || member.photoUrl!.isEmpty)
                        ? Icon(
                            Icons.person_rounded,
                            color: member.isMissing ? AppColors.red : AppColors.navy,
                            size: 20,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (member.relationship != null &&
                                member.relationship!.isNotEmpty)
                              member.relationship,
                            if (member.age != null) '${member.age} yrs',
                            if (member.detail != null &&
                                member.detail!.isNotEmpty)
                              member.detail,
                          ].join(' • '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (member.isMissing)
                    const StatusPill(
                      'reportedMissing',
                      color: AppColors.red,
                      background: AppColors.redSoft,
                    )
                  else
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        side: const BorderSide(color: AppColors.orange),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () =>
                          _openMissingReport(context, member: member),
                      child: Text(
                        strings.tr('reportMemberMissing'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.orange,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 24),
        const SectionTitle('quickActions'),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.assignment_outlined,
          title: 'myReports',
          onTap: () => openScreen(context, const CasesScreen()),
        ),
        const SizedBox(height: 9),
        ActionTile(
          icon: Icons.map_outlined,
          title: 'familyMap',
          onTap: () => openScreen(context, const MapScreen(title: 'familyMap')),
        ),
        const SizedBox(height: 9),
        ActionTile(
          icon: Icons.local_hospital_outlined,
          title: 'helpCentres',
          onTap: () => openScreen(context, const HelpCentresScreen()),
        ),
      ],
    );
  }
}

class IndividualDashboard extends StatefulWidget {
  const IndividualDashboard({super.key, this.cases = const []});
  final List<CaseRecord> cases;

  @override
  State<IndividualDashboard> createState() => _IndividualDashboardState();
}

class _IndividualDashboardState extends State<IndividualDashboard> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    CaseService.instance.syncFromBackend();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CaseService.instance.casesNotifier,
      builder: (context, _) {
        final myCases = CaseService.instance.myReports;
        final pages = [
          const _IndividualHome(),
          CasesContent(title: 'myReports', records: myCases),
          const MapContent(title: 'nearbyHelpCentres'),
          const ProfileContent(roleKey: 'individualProfile'),
        ];
        return KumbhPage(
          bottomNavigationBar: DashboardBottomNav(
            index: index,
            onSelected: (value) => setState(() => index = value),
          ),
          child: pages[index],
        );
      },
    );
  }
}

class _IndividualHome extends StatefulWidget {
  const _IndividualHome();

  @override
  State<_IndividualHome> createState() => _IndividualHomeState();
}

class _IndividualHomeState extends State<_IndividualHome> {
  final _picker = ImagePicker();
  bool _isSearchingPhoto = false;
  String? _searchPhotoPath;
  Map<String, dynamic>? _photoMatchResult;
  bool _hasSearched = false;

  List<dynamic> _liveMissingReports = [];
  bool _isLoadingFeed = true;

  @override
  void initState() {
    super.initState();
    _fetchLiveMissing();
  }

  Future<void> _fetchLiveMissing() async {
    setState(() => _isLoadingFeed = true);
    try {
      final res = await ApiClient.get('/missing-reports');
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        if (mounted) {
          setState(() {
            _liveMissingReports = list.where((item) => item['status'] == 'missing').toList();
            _isLoadingFeed = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Error loading live missing cases: $e');
    }
    if (mounted) {
      setState(() => _isLoadingFeed = false);
    }
  }

  Future<void> _pickPhotoAndSearch(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (image == null || !mounted) return;

    setState(() {
      _searchPhotoPath = image.path;
      _isSearchingPhoto = true;
      _hasSearched = true;
      _photoMatchResult = null;
    });

    try {
      final uri = Uri.parse('${ApiClient.baseUrl}/matches/search-by-photo');
      final token = await ApiClient.getToken();
      final request = http.MultipartRequest('POST', uri);
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath('file', image.path));

      final streamed = await request.send().timeout(const Duration(seconds: 20));
      final resp = await http.Response.fromStream(streamed);

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final data = jsonDecode(resp.body);
        if (mounted) {
          setState(() {
            _photoMatchResult = data;
          });
        }
      }
    } catch (e) {
      debugPrint('Search by photo error: $e');
    } finally {
      if (mounted) {
        setState(() => _isSearchingPhoto = false);
      }
    }
  }

  void _showSearchPhotoSheet() {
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
                context.l10n.tr('searchByPhoto'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.tr('searchByPhotoSubtitle'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.orange),
                title: Text(context.l10n.tr('takePhoto')),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhotoAndSearch(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.navy),
                title: Text(context.l10n.tr('chooseFromGallery')),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhotoAndSearch(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;

    return RefreshIndicator(
      onRefresh: _fetchLiveMissing,
      color: AppColors.orange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.tr('individualDashboard'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            strings.tr('howCanWeHelp'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),

          // Search by Photo Header Card
          SurfaceCard(
            color: AppColors.orangeSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.face_retouching_natural_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.tr('searchByPhoto'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.tr('searchByPhotoSubtitle'),
                            style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _isSearchingPhoto ? null : _showSearchPhotoSheet,
                        icon: const Icon(Icons.camera_alt_rounded, size: 18),
                        label: Text(strings.tr('scanFace')),
                      ),
                    ),
                    if (_hasSearched) ...[
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        tooltip: 'Clear search',
                        onPressed: () {
                          setState(() {
                            _hasSearched = false;
                            _searchPhotoPath = null;
                            _photoMatchResult = null;
                          });
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ],
                ),

                // Photo search status & results
                if (_isSearchingPhoto) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.orange),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          strings.tr('scanningFaces'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ] else if (_hasSearched && _photoMatchResult != null) ...[
                  const SizedBox(height: 16),
                  if (_photoMatchResult!['top_match'] != null) ...[
                    _buildCandidateMatchCard(_photoMatchResult!['top_match'])
                  ] else ...[
                    SurfaceCard(
                      child: Column(
                        children: [
                          const Icon(Icons.person_search_outlined, size: 36, color: AppColors.muted),
                          const SizedBox(height: 8),
                          Text(
                            strings.tr('noMatchFound'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          SecondaryButton(
                            label: 'fileGeneralFoundReport',
                            onPressed: () => openScreen(
                              context,
                              FoundPersonScreen(initialPhotoUrl: _searchPhotoPath),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ActionTile(
                  icon: Icons.person_search_outlined,
                  title: 'foundSomeone',
                  subtitle: 'shareFoundInformation',
                  iconColor: AppColors.green,
                  iconBackground: AppColors.greenSoft,
                  onTap: () => openScreen(context, const FoundPersonScreen()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ActionTile(
                  icon: Icons.local_hospital_outlined,
                  title: 'nearbyHelpCentres',
                  subtitle: 'helpCentresFromServer',
                  onTap: () => openScreen(context, const HelpCentresScreen()),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Live Missing Feed
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.tr('liveMissingCases'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              StatusPill(
                '${_liveMissingReports.length} ${strings.tr('activeCases')}',
                color: AppColors.navy,
                background: AppColors.blueSoft,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            strings.tr('liveMissingSubtitle'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),

          if (_isLoadingFeed) ...[
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: AppColors.orange),
              ),
            ),
          ] else if (_liveMissingReports.isEmpty) ...[
            EmptyState(
              title: 'noActiveMissingCases',
              message: 'pullToRefresh',
              icon: Icons.person_search_outlined,
            ),
          ] else ...[
            for (final report in _liveMissingReports) ...[
              _buildMissingReportCard(report),
              const SizedBox(height: 12),
            ],
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildCandidateMatchCard(Map<String, dynamic> match) {
    final strings = context.l10n;
    final score = (match['similarity_score'] as num?)?.toDouble() ?? 0.0;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppPhoto(
                photoUrl: match['photo_url']?.toString(),
                width: 68,
                height: 68,
                borderRadius: 12,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            match['person_name']?.toString() ?? 'Missing Person',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                        StatusPill(
                          '${score.toStringAsFixed(0)}% match',
                          color: AppColors.green,
                          background: AppColors.greenSoft,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${match['age'] != null ? '${match['age']} yrs' : ''}${match['gender'] != null ? ' • ${match['gender']}' : ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (match['last_seen_location_name'] != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Last seen: ${match['last_seen_location_name']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: AppColors.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.orangeSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.orange),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    strings.tr('possibleMatchNotice'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'linkToThisCase',
            icon: Icons.assignment_turned_in_outlined,
            onPressed: () {
              openScreen(
                context,
                FoundPersonScreen(
                  initialName: match['person_name']?.toString(),
                  initialAge: match['age']?.toString(),
                  initialDescription: match['description']?.toString(),
                  initialPhotoUrl: _searchPhotoPath,
                  matchedMissingReportId: match['missing_report_id']?.toString(),
                  similarityScore: score,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMissingReportCard(dynamic report) {
    final caseRecord = CaseRecord(
      id: report['case_code']?.toString() ?? report['id']?.toString() ?? '',
      name: report['person_name']?.toString() ?? 'Missing Person',
      status: report['status']?.toString() ?? 'missing',
      detail: '${report['last_seen_location_name'] ?? ''} • ${report['description'] ?? ''}',
      age: report['age']?.toString(),
      gender: report['gender']?.toString(),
      location: report['last_seen_location_name']?.toString(),
      latitude: (report['last_seen_latitude'] as num?)?.toDouble(),
      longitude: (report['last_seen_longitude'] as num?)?.toDouble(),
      lastSeenTime: report['last_seen_time']?.toString(),
      description: report['description']?.toString(),
      emergencyContact: report['reporter_contact']?.toString(),
      photoUrl: report['photo_url']?.toString(),
      isMyReport: false,
      createdAt: report['created_at'] != null ? DateTime.tryParse(report['created_at']) : null,
    );

    return SurfaceCard(
      child: InkWell(
        onTap: () => openScreen(context, CaseDetailsScreen(caseRecord: caseRecord)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppPhoto(
                  photoUrl: report['photo_url']?.toString(),
                  width: 60,
                  height: 60,
                  borderRadius: 12,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              caseRecord.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ),
                          StatusPill(caseRecord.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${caseRecord.age != null ? 'Age: ${caseRecord.age}' : ''}${caseRecord.gender != null ? ' • ${caseRecord.gender}' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (caseRecord.location != null && caseRecord.location!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 12, color: AppColors.orange),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                caseRecord.location!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: AppColors.muted),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (caseRecord.description != null && caseRecord.description!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                caseRecord.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.inkMuted, height: 1.35),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: AppColors.greenSoft,
                    foregroundColor: AppColors.green,
                  ),
                  onPressed: () {
                    openScreen(
                      context,
                      FoundPersonScreen(
                        initialName: caseRecord.name,
                        initialAge: caseRecord.age,
                        initialDescription: caseRecord.description,
                        matchedMissingReportId: report['id']?.toString(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.person_pin_rounded, size: 16),
                  label: const Text('Found this person'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({
    super.key,
    this.cases = const [],
    this.mapPoints = const [],
  });
  final List<CaseRecord> cases;
  final List<MapPoint> mapPoints;

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  int index = 1;

  @override
  void initState() {
    super.initState();
    CaseService.instance.syncFromBackend();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CaseService.instance.casesNotifier,
      builder: (context, _) {
        final allCases = CaseService.instance.allCases;
        final pages = [
          _StaffHome(records: allCases),
          _StaffHome(records: allCases),
          MapContent(title: 'caseMap', points: widget.mapPoints),
          const ProfileContent(roleKey: 'departmentAccount'),
        ];
        return KumbhPage(
          bottomNavigationBar: DashboardBottomNav(
            index: index,
            onSelected: (value) => setState(() => index = value),
          ),
          child: pages[index],
        );
      },
    );
  }
}

class _StaffHome extends StatelessWidget {
  const _StaffHome({required this.records});
  final List<CaseRecord> records;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusPill(
          'staffVerified',
          color: AppColors.green,
          background: AppColors.greenSoft,
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.tr('lostFoundDashboard'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.tr('liveDepartmentData'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(
              child: _StatCard(value: records.length, label: 'totalCases'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                value: records
                    .where((c) => c.status.toLowerCase() == 'missing')
                    .length,
                label: 'activeCases',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                value: records
                    .where((c) => c.status.toLowerCase() == 'found')
                    .length,
                label: 'matchesToReview',
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        const SectionTitle('priorityCases'),
        const SizedBox(height: 12),
        if (records.isEmpty)
          const EmptyState(
            title: 'noCases',
            message: 'staffCasesEmptyMessage',
            icon: Icons.assignment_outlined,
          )
        else
          for (final record in records) ...[
            ActionTile(
              icon: Icons.assignment_outlined,
              title: record.name,
              subtitle: record.detail,
              trailing: StatusPill(record.status),
              onTap: () => openScreen(
                context,
                CaseDetailsScreen(caseRecord: record),
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.tr(label),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class CasesScreen extends StatefulWidget {
  const CasesScreen({
    super.key,
    this.searchMode = false,
    this.records,
  });
  final bool searchMode;
  final List<CaseRecord>? records;

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CaseService.instance.casesNotifier,
      builder: (context, _) {
        final sourceCases = widget.records ??
            (widget.searchMode
                ? CaseService.instance.allCases
                : CaseService.instance.myReports);

        final filtered = _query.isEmpty
            ? sourceCases
            : sourceCases.where((c) {
                final q = _query.toLowerCase();
                return c.name.toLowerCase().contains(q) ||
                    c.id.toLowerCase().contains(q) ||
                    c.detail.toLowerCase().contains(q) ||
                    c.status.toLowerCase().contains(q) ||
                    (c.location?.toLowerCase().contains(q) ?? false);
              }).toList();

        return KumbhPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackHeader(
                title: widget.searchMode ? 'searchCases' : 'myReports',
                subtitle:
                    widget.searchMode ? 'searchCasesSubtitle' : 'reportsSubtitle',
              ),
              const SizedBox(height: 24),
              if (widget.searchMode) ...[
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _query = val.trim()),
                  decoration: InputDecoration(
                    hintText: context.l10n.tr('searchCasesHint'),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 18),
              ],
              CasesContent(
                title: widget.searchMode ? 'searchResults' : 'recentCases',
                showHeader: false,
                records: filtered,
              ),
            ],
          ),
        );
      },
    );
  }
}

class CasesContent extends StatelessWidget {
  const CasesContent({
    required this.title,
    super.key,
    this.showHeader = true,
    this.records = const [],
  });
  final String title;
  final bool showHeader;
  final List<CaseRecord> records;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Text(
            context.l10n.tr(title),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.tr('reportsSubtitle'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 28),
        ] else ...[
          SectionTitle(title),
          const SizedBox(height: 14),
        ],
        if (records.isEmpty)
          const EmptyState(
            title: 'nothingHereYet',
            message: 'casesEmptyMessage',
            icon: Icons.assignment_outlined,
          )
        else
          for (final record in records) ...[
            InkWell(
              onTap: () => openScreen(
                context,
                CaseDetailsScreen(caseRecord: record),
              ),
              borderRadius: BorderRadius.circular(16),
              child: SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                record.id,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: AppColors.slate,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(record.status),
                      ],
                    ),
                    if (record.detail.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        record.detail,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.touch_app_outlined,
                          size: 14,
                          color: AppColors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          context.l10n.tr('caseDetails'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.orange,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.slate,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class MapPoint {
  const MapPoint({
    required this.position,
    required this.title,
    this.subtitle,
    this.icon = Icons.location_on_rounded,
    this.color = AppColors.orange,
    this.phone,
    this.isLiveLocation = false,
    this.isCentre = false,
  });

  final LatLng position;
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final String? phone;
  final bool isLiveLocation;
  final bool isCentre;

  static const doonUniversity = MapPoint(
    position: LatLng(30.2664, 78.0435),
    title: 'doonUniversityCentre',
    subtitle: 'doonUniversityAddress',
    icon: Icons.local_hospital_rounded,
    color: AppColors.orange,
    phone: '+911352533105',
    isCentre: true,
  );

  static const defaultLiveLocation = MapPoint(
    position: LatLng(30.2692, 78.0415),
    title: 'yourLiveLocation',
    subtitle: 'Dehradun, Uttarakhand',
    icon: Icons.my_location_rounded,
    color: AppColors.navy,
    isLiveLocation: true,
  );

  static const defaultPoints = [doonUniversity, defaultLiveLocation];
}

class MapScreen extends StatelessWidget {
  const MapScreen({required this.title, super.key, this.points = const []});
  final String title;
  final List<MapPoint> points;

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(title: title, subtitle: 'mapRealDataSubtitle'),
          const SizedBox(height: 24),
          MapContent(title: title, showHeader: false, points: points),
        ],
      ),
    );
  }
}

class MapContent extends StatelessWidget {
  const MapContent({
    required this.title,
    super.key,
    this.showHeader = true,
    this.points = const [],
  });
  final String title;
  final bool showHeader;
  final List<MapPoint> points;

  @override
  Widget build(BuildContext context) {
    final effectivePoints = points.isEmpty ? MapPoint.defaultPoints : points;
    final strings = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Text(
            strings.tr(title),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            strings.tr('mapRealDataSubtitle'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
        ],
        MapCanvas(height: 380, markers: effectivePoints),
        const SizedBox(height: 18),
        for (final point in effectivePoints) ...[
          SurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: point.isLiveLocation
                          ? AppColors.blueSoft
                          : AppColors.orangeSoft,
                      child: Icon(
                        point.icon,
                        color: point.isLiveLocation
                            ? AppColors.navy
                            : AppColors.orange,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.tr(point.title),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (point.subtitle != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              strings.tr(point.subtitle!),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (point.isCentre)
                      const StatusPill(
                        'nearestCentre',
                        color: AppColors.orange,
                        background: AppColors.orangeSoft,
                      )
                    else if (point.isLiveLocation)
                      const StatusPill(
                        'yourLiveLocation',
                        color: AppColors.navy,
                        background: AppColors.blueSoft,
                      ),
                  ],
                ),
                if (point.isCentre) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.directions_rounded, size: 18),
                          label: Text(strings.tr('getDirections')),
                          onPressed: () {
                            final uri = Uri.parse(
                              'https://www.google.com/maps/dir/?api=1&destination=${point.position.latitude},${point.position.longitude}',
                            );
                            launchUrl(uri, mode: LaunchMode.externalApplication);
                          },
                        ),
                      ),
                      if (point.phone != null) ...[
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.navy),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(
                            Icons.phone_rounded,
                            size: 18,
                            color: AppColors.navy,
                          ),
                          label: Text(
                            strings.tr('callCentre'),
                            style: const TextStyle(color: AppColors.navy),
                          ),
                          onPressed: () {
                            final uri = Uri.parse('tel:${point.phone}');
                            launchUrl(uri);
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class MapCanvas extends StatefulWidget {
  const MapCanvas({
    super.key,
    this.height = 320,
    this.onPositionSelected,
    this.markers = const [],
    this.locationService = const LocationService(),
  });

  final double height;
  final ValueChanged<LatLng>? onPositionSelected;
  final List<MapPoint> markers;
  final LocationService locationService;

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends State<MapCanvas> {
  static const _tileUrl = String.fromEnvironment(
    'OSM_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );
  static const _defaultCenter = LatLng(30.2664, 78.0435); // Doon University, Dehradun
  final MapController _mapController = MapController();
  StreamSubscription<LatLng>? _locationSubscription;
  LatLng _liveLocation = LocationService.defaultFallbackLocation;
  LatLng? selectedPoint;

  @override
  void initState() {
    super.initState();
    _locationSubscription = widget.locationService.getLiveLocationStream().listen(
      (pos) {
        if (mounted) {
          setState(() => _liveLocation = pos);
        }
      },
    );
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }

  void _centerOnLiveLocation() {
    _mapController.move(_liveLocation, 16);
  }

  @override
  Widget build(BuildContext context) {
    final baseMarkers =
        widget.markers.isEmpty ? MapPoint.defaultPoints : widget.markers;

    // Dynamically update the live location marker position
    final effectiveMarkers = baseMarkers.map((m) {
      if (m.isLiveLocation) {
        return MapPoint(
          position: _liveLocation,
          title: m.title,
          subtitle: m.subtitle,
          icon: m.icon,
          color: m.color,
          isLiveLocation: true,
        );
      }
      return m;
    }).toList();

    final mapMarkers = [
      for (final point in effectiveMarkers)
        Marker(
          point: point.position,
          width: point.isLiveLocation ? 50 : 46,
          height: point.isLiveLocation ? 50 : 46,
          child: point.isLiveLocation
              ? _LiveLocationMarker()
              : _MapMarker(icon: point.icon, color: point.color),
        ),
      if (selectedPoint != null)
        Marker(
          point: selectedPoint!,
          width: 52,
          height: 52,
          child: const _MapMarker(
            icon: Icons.location_on_rounded,
            color: AppColors.red,
          ),
        ),
    ];

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: effectiveMarkers.isNotEmpty
                    ? effectiveMarkers.first.position
                    : _defaultCenter,
                initialZoom: 15,
                minZoom: 2,
                maxZoom: 19,
                onTap: (_, point) {
                  setState(() => selectedPoint = point);
                  widget.onPositionSelected?.call(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: _tileUrl,
                  userAgentPackageName: 'org.sangam.mobile',
                  maxNativeZoom: 19,
                ),
                if (mapMarkers.isNotEmpty) MarkerLayer(markers: mapMarkers),
                SimpleAttributionWidget(
                  source: Text(
                    context.l10n.tr('osmAttribution'),
                    style: const TextStyle(fontSize: 10, color: AppColors.navy),
                  ),
                  onTap: () => launchUrl(
                    Uri.parse('https://www.openstreetmap.org/copyright'),
                    mode: LaunchMode.externalApplication,
                  ),
                  backgroundColor: const Color(0xEFFFFFFF),
                ),
              ],
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: FloatingActionButton.small(
                heroTag: 'map_live_location_${widget.key.toString()}',
                backgroundColor: Colors.white,
                foregroundColor: AppColors.navy,
                elevation: 4,
                onPressed: _centerOnLiveLocation,
                child: const Icon(Icons.my_location_rounded, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveLocationMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.navy.withValues(alpha: 0.2),
          ),
        ),
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}

class _MapMarker extends StatelessWidget {
  const _MapMarker({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: .24),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Icon(icon, color: Colors.white, size: 24),
  );
}

class HelpCentresScreen extends StatefulWidget {
  const HelpCentresScreen({
    super.key,
    this.centres = const [],
    this.locationService = const LocationService(),
  });

  final List<MapPoint> centres;
  final LocationService locationService;

  @override
  State<HelpCentresScreen> createState() => _HelpCentresScreenState();
}

class _HelpCentresScreenState extends State<HelpCentresScreen> {
  StreamSubscription<LatLng>? _subscription;
  LatLng _liveLocation = LocationService.defaultFallbackLocation;

  @override
  void initState() {
    super.initState();
    _subscription = widget.locationService.getLiveLocationStream().listen((pos) {
      if (mounted) setState(() => _liveLocation = pos);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveCentres =
        widget.centres.isEmpty ? const [MapPoint.doonUniversity] : widget.centres;
    final strings = context.l10n;

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'nearbyHelpCentres',
            subtitle: 'helpCentresFromServer',
          ),
          const SizedBox(height: 24),
          MapCanvas(
            height: 280,
            markers: [
              ...effectiveCentres,
              MapPoint(
                position: _liveLocation,
                title: 'yourLiveLocation',
                subtitle: 'Dehradun, Uttarakhand',
                icon: Icons.my_location_rounded,
                color: AppColors.navy,
                isLiveLocation: true,
              ),
            ],
            locationService: widget.locationService,
          ),
          const SizedBox(height: 24),
          Text(
            strings.tr('nearestCentre'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          for (final centre in effectiveCentres) ...[
            SurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.orangeSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.local_hospital_rounded,
                          color: AppColors.orange,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    strings.tr(centre.title),
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.orangeSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${LocationService.formatDistance(_liveLocation, centre.position)} away',
                                    style: const TextStyle(
                                      color: AppColors.orange,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (centre.subtitle != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                strings.tr(centre.subtitle!),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.directions_rounded, size: 20),
                          label: Text(
                            strings.tr('getDirections'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          onPressed: () {
                            final uri = Uri.parse(
                              'https://www.google.com/maps/dir/?api=1&origin=${_liveLocation.latitude},${_liveLocation.longitude}&destination=${centre.position.latitude},${centre.position.longitude}',
                            );
                            launchUrl(uri, mode: LaunchMode.externalApplication);
                          },
                        ),
                      ),
                      if (centre.phone != null) ...[
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            side: const BorderSide(color: AppColors.navy),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(
                            Icons.phone_rounded,
                            size: 18,
                            color: AppColors.navy,
                          ),
                          label: Text(
                            strings.tr('callCentre'),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            final uri = Uri.parse('tel:${centre.phone}');
                            launchUrl(uri);
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class ProfileContent extends StatefulWidget {
  const ProfileContent({
    required this.roleKey,
    super.key,
    this.name,
    this.profileStore,
    this.imagePicker,
    this.imageFileStore,
  });

  final String roleKey;
  final String? name;
  final ProfileStore? profileStore;
  final ProfileImagePicker? imagePicker;
  final ProfileImageFileStore? imageFileStore;

  @override
  State<ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends State<ProfileContent> {
  late final ProfileStore _profileStore =
      widget.profileStore ?? SharedPreferencesProfileStore();
  late final ProfileImagePicker _imagePicker =
      widget.imagePicker ?? DeviceProfileImagePicker();
  late final ProfileImageFileStore _imageFileStore =
      widget.imageFileStore ?? ApplicationProfileImageFileStore();

  String? photoPath;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    _restorePhoto();
  }

  Future<void> _restorePhoto() async {
    try {
      final storedPath = await _profileStore.readPhotoPath();
      if (storedPath != null && await File(storedPath).exists()) {
        if (mounted) setState(() => photoPath = storedPath);
      } else if (storedPath != null) {
        await _profileStore.removePhotoPath();
      }

      final recovered = await _imagePicker.recoverLostImage();
      if (recovered != null) await _savePickedImage(recovered);
    } on Exception {
      // A missing or unreadable saved image falls back to the default avatar.
    }
  }

  Future<void> _showPhotoSourceSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('profile-take-photo'),
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(context.l10n.tr('takePhoto')),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              key: const Key('profile-choose-device'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.tr('chooseFromDevice')),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    await _pickPhoto(source);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => busy = true);
    try {
      final image = await _imagePicker.pick(source);
      if (!mounted) return;
      if (image == null) {
        _showMessage('photoSelectionCancelled');
        return;
      }
      await _savePickedImage(image);
      if (mounted) _showMessage('profilePhotoUpdated');
    } on PlatformException catch (error) {
      if (!mounted) return;
      final denied =
          error.code.contains('denied') ||
          error.code.contains('restricted') ||
          error.code.contains('permission');
      _showMessage(denied ? 'photoPermissionDenied' : 'photoSelectionFailed');
    } on Exception {
      if (mounted) _showMessage('photoSelectionFailed');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _savePickedImage(XFile image) async {
    final savedPath = await _imageFileStore.persist(image);
    await _profileStore.writePhotoPath(savedPath);
    if (mounted) setState(() => photoPath = savedPath);
  }

  void _showMessage(String key) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.tr(key))));
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.tr('signOut')),
        content: Text(context.l10n.tr('signOutConfirmation')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.tr('signOut')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => busy = true);
    try {
      await _profileStore.clearSession();
      if (!mounted) return;
      await context.read<AuthService>().logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SplashScreen()),
        (_) => false,
      );
    } on Exception {
      if (mounted) {
        setState(() => busy = false);
        _showMessage('signOutFailed');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileName = widget.name?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.tr('profile'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
        SurfaceCard(
          child: Column(
            children: [
              Row(
                children: [
                  _ProfileAvatar(
                    path: photoPath,
                    busy: busy,
                    onTap: busy ? null : _showPhotoSourceSheet,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profileName == null || profileName.isEmpty
                              ? context.l10n.tr('profileNotLoaded')
                              : profileName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.l10n.tr(widget.roleKey),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (context.watch<AuthService>().currentUserUniqueCode != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${context.watch<AuthService>().currentUserUniqueCode}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.orange,
                                ),
                          ),
                        ],
                        if (context.watch<AuthService>().currentUserEmail != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.email_outlined, size: 14, color: AppColors.slate),
                              const SizedBox(width: 4),
                              Text(
                                context.watch<AuthService>().currentUserEmail!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.verified_rounded, size: 14, color: AppColors.green),
                            ],
                          ),
                        ],
                        if (context.watch<AuthService>().currentUserPhone != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.phone_outlined, size: 14, color: AppColors.slate),
                              const SizedBox(width: 4),
                              Text(
                                context.watch<AuthService>().currentUserPhone!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.redSoft,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  context.l10n.tr('notVerified'),
                                  style: const TextStyle(fontSize: 10, color: AppColors.red, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.tr('tapPhotoToUpdate'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ActionTile(
          key: const Key('profile-edit'),
          icon: Icons.manage_accounts_outlined,
          title: 'editProfile',
          onTap: () => openScreen(context, const EditProfileScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          key: const Key('profile-language'),
          icon: Icons.language_rounded,
          title: 'language',
          subtitle: context.l10n.currentLanguageName,
          onTap: () => openScreen(context, const LanguageScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          key: const Key('profile-privacy'),
          icon: Icons.privacy_tip_outlined,
          title: 'privacy',
          onTap: () => openScreen(context, const PrivacyScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          key: const Key('profile-help'),
          icon: Icons.support_agent_outlined,
          title: 'helpSupport',
          onTap: () => openScreen(context, const HelpSupportScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          key: const Key('profile-about'),
          icon: Icons.info_outline_rounded,
          title: 'aboutApp',
          onTap: () => openScreen(context, const AboutScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          key: const Key('profile-logout'),
          icon: Icons.logout_rounded,
          title: 'signOut',
          iconColor: AppColors.red,
          iconBackground: AppColors.redSoft,
          onTap: busy ? null : _logout,
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.path,
    required this.busy,
    required this.onTap,
  });

  final String? path;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final imageFile = path == null ? null : File(path!);
    final hasImage = imageFile?.existsSync() ?? false;
    return Semantics(
      button: true,
      label: context.l10n.tr('changeProfilePhoto'),
      child: InkWell(
        key: const Key('profile-photo'),
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 38,
              backgroundColor: AppColors.blueSoft,
              foregroundColor: AppColors.navy,
              backgroundImage: hasImage ? FileImage(imageFile!) : null,
              child: busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : hasImage
                  ? null
                  : const Icon(Icons.person_outline_rounded, size: 34),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MembersScreen extends StatefulWidget {
  const MembersScreen({
    super.key,
    this.initialMembers = const [],
    this.onMemberAdded,
    this.onReportMissing,
  });

  final List<FamilyMember> initialMembers;
  final ValueChanged<FamilyMember>? onMemberAdded;
  final ValueChanged<FamilyMember>? onReportMissing;

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  late final List<FamilyMember> members = [...widget.initialMembers];

  Future<void> _addMember() async {
    final controller = TextEditingController();
    final ageController = TextEditingController();
    final relationshipController = TextEditingController();
    String? photoPath;
    String? errorText;
    final picker = ImagePicker();

    final result = await showDialog<FamilyMember>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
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
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    final image = await picker.pickImage(
                      source: ImageSource.camera,
                      imageQuality: 80,
                      maxWidth: 800,
                    );
                    if (image != null) {
                      setDialogState(() {
                        photoPath = image.path;
                        errorText = null;
                      });
                    }
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.blueSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: errorText != null ? AppColors.red : AppColors.slate.withValues(alpha: 0.3),
                      ),
                      image: photoPath != null
                          ? DecorationImage(
                              image: FileImage(File(photoPath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: photoPath == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.camera_alt_rounded, size: 32, color: AppColors.navy),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.tr('takePhoto'),
                                style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 4),
                  Text(errorText!, style: const TextStyle(color: AppColors.red, fontSize: 12)),
                ],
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
                if (photoPath == null) {
                  setDialogState(() => errorText = context.l10n.tr('photoRequired'));
                  return;
                }
                final parsedAge = int.tryParse(ageController.text.trim());
                final relation = relationshipController.text.trim();
                final member = FamilyMember(
                  name: name,
                  age: parsedAge,
                  relationship: relation.isEmpty ? null : relation,
                  photoUrl: photoPath,
                  id: 'MEM-${DateTime.now().millisecondsSinceEpoch % 10000}',
                );
                Navigator.pop(dialogContext, member);
              },
              child: Text(context.l10n.tr('add')),
            ),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(milliseconds: 400), () {
      controller.dispose();
      ageController.dispose();
      relationshipController.dispose();
    });

    if (!mounted || result == null) return;

    // Upload photo and save to database
    setState(() {}); // trigger rebuild to show loading if needed
    try {
      String? serverPhotoUrl;
      if (result.photoUrl != null && result.photoUrl!.isNotEmpty) {
        serverPhotoUrl = await ApiClient.uploadPhoto(result.photoUrl!);
      }

      final res = await ApiClient.post('/family-members/add', body: {
        'full_name': result.name,
        if (result.age != null) 'age': result.age,
        if (result.relationship != null) 'relationship': result.relationship,
        if (serverPhotoUrl != null) 'photo_url': serverPhotoUrl,
      });

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final saved = jsonDecode(res.body);
        final savedMember = FamilyMember(
          id: saved['id']?.toString(),
          name: saved['full_name']?.toString() ?? result.name,
          age: saved['age'] as int?,
          relationship: saved['relationship']?.toString(),
          photoUrl: saved['photo_url']?.toString(),
          detail: saved['member_code']?.toString(),
        );
        setState(() => members.add(savedMember));
        widget.onMemberAdded?.call(savedMember);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${savedMember.name} added (${savedMember.detail ?? ''})'),
              backgroundColor: AppColors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        // Fallback: add locally anyway
        setState(() => members.add(result));
        widget.onMemberAdded?.call(result);
      }
    } catch (e) {
      debugPrint('Error saving member to DB: $e');
      setState(() => members.add(result));
      widget.onMemberAdded?.call(result);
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
            title: 'familyMembers',
            subtitle: 'manageFamilyProfiles',
          ),
          const SizedBox(height: 24),
          if (members.isEmpty)
            const EmptyState(
              title: 'noFamilyMembers',
              message: 'familyMembersEmptyMessage',
              icon: Icons.group_outlined,
            )
          else
            for (final member in members) ...[
              SurfaceCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: member.isMissing
                          ? AppColors.redSoft
                          : AppColors.blueSoft,
                      backgroundImage: member.photoUrl != null && member.photoUrl!.isNotEmpty
                          ? NetworkImage(ApiClient.resolveUrl(member.photoUrl))
                          : null,
                      child: (member.photoUrl == null || member.photoUrl!.isEmpty)
                          ? Icon(
                              Icons.person_rounded,
                              color: member.isMissing ? AppColors.red : AppColors.navy,
                              size: 20,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              if (member.relationship != null &&
                                  member.relationship!.isNotEmpty)
                                member.relationship,
                              if (member.age != null) '${member.age} yrs',
                              if (member.detail != null &&
                                  member.detail!.isNotEmpty)
                                member.detail,
                            ].join(' • '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (member.isMissing)
                      const StatusPill(
                        'reportedMissing',
                        color: AppColors.red,
                        background: AppColors.redSoft,
                      )
                    else if (widget.onReportMissing != null)
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          side: const BorderSide(color: AppColors.orange),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => widget.onReportMissing!(member),
                        child: Text(
                          strings.tr('reportMemberMissing'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.orange,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'addFamilyMember',
            icon: Icons.person_add_alt_1_rounded,
            onPressed: _addMember,
          ),
        ],
      ),
    );
  }
}
