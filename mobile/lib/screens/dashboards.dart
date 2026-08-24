import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../services/auth_service.dart';
import '../services/profile_services.dart';
import '../services/report_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'onboarding.dart';
import 'profile_flow.dart';
import 'report_flow.dart';
import 'package:provider/provider.dart';

class MapPoint {
  const MapPoint({
    required this.position,
    required this.title,
    this.subtitle,
    this.icon = Icons.location_on_rounded,
    this.color = AppColors.orange,
  });

  final LatLng position;
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
}

class FamilyMember {
  const FamilyMember({required this.name, this.detail});

  final String name;
  final String? detail;
}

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

  @override
  Widget build(BuildContext context) {
    final pages = [
      _FamilyHome(members: widget.members),
      CasesContent(title: 'myFamilyCases', records: widget.cases),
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
  }
}

class _FamilyHome extends StatelessWidget {
  const _FamilyHome({required this.members});
  final List<FamilyMember> members;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.tr('familyDashboard'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.tr('familyDashboardSubtitle'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        SurfaceCard(
          color: AppColors.orangeSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.tr('someoneMissing'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.tr('createReportPrompt'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => openScreen(
                  context,
                  const MissingDetailsScreen(isFamily: true),
                ),
                child: Text(context.l10n.tr('reportMissingPerson')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle('familyMembers'),
        const SizedBox(height: 12),
        if (members.isEmpty)
          const EmptyState(
            title: 'noFamilyMembers',
            message: 'familyMembersEmptyMessage',
            icon: Icons.group_outlined,
          )
        else
          for (final member in members) ...[
            ActionTile(
              icon: Icons.person_outline_rounded,
              title: member.name,
              subtitle: member.detail,
              onTap: () {},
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
        const SizedBox(height: 9),
        ActionTile(
          icon: Icons.group_outlined,
          title: 'manageMembers',
          onTap: () =>
              openScreen(context, MembersScreen(initialMembers: members)),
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
  List<CaseRecord> _fetchedCases = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCases();
  }

  Future<void> _loadCases() async {
    final reportService = context.read<ReportService>();
    final missing = await reportService.fetchMissingReports();
    final List<CaseRecord> records = [];
    for (var report in missing) {
      records.add(CaseRecord(
        id: report['case_code']?.toString() ?? report['id']?.toString() ?? '',
        name: report['person_name']?.toString() ?? 'Unknown',
        status: report['status']?.toString() ?? 'pending',
        detail: report['description']?.toString() ?? '',
      ));
    }
    if (mounted) {
      setState(() {
        _fetchedCases = records;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _IndividualHome(),
      _isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : CasesContent(title: 'myReports', records: _fetchedCases),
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
  }
}

class _IndividualHome extends StatelessWidget {
  const _IndividualHome();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.tr('individualDashboard'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.tr('howCanWeHelp'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        ActionTile(
          icon: Icons.campaign_outlined,
          title: 'reportMissingPerson',
          subtitle: 'submitMissingCase',
          iconColor: AppColors.orange,
          iconBackground: AppColors.orangeSoft,
          onTap: () => openScreen(context, const MissingDetailsScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.person_search_outlined,
          title: 'foundSomeone',
          subtitle: 'shareFoundInformation',
          iconColor: AppColors.green,
          iconBackground: AppColors.greenSoft,
          onTap: () => openScreen(context, const FoundPersonScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.assignment_outlined,
          title: 'myReports',
          subtitle: 'reviewSubmittedCases',
          onTap: () => openScreen(context, const CasesScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.local_hospital_outlined,
          title: 'nearbyHelpCentres',
          subtitle: 'helpCentresFromServer',
          onTap: () => openScreen(context, const HelpCentresScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.search_rounded,
          title: 'searchCases',
          subtitle: 'searchCasesSubtitle',
          onTap: () => openScreen(context, const CasesScreen(searchMode: true)),
        ),
      ],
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
  List<CaseRecord> _allCases = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCases();
  }

  Future<void> _loadCases() async {
    final reportService = context.read<ReportService>();
    final missing = await reportService.fetchMissingReports();
    final found = await reportService.fetchFoundReports();
    
    final List<CaseRecord> records = [];
    for (var report in missing) {
      records.add(CaseRecord(
        id: report['case_code']?.toString() ?? report['id']?.toString() ?? '',
        name: report['person_name']?.toString() ?? 'Unknown',
        status: report['status']?.toString() ?? 'pending',
        detail: report['description']?.toString() ?? '',
      ));
    }
    for (var report in found) {
      records.add(CaseRecord(
        id: report['case_code']?.toString() ?? report['id']?.toString() ?? '',
        name: report['person_name']?.toString() ?? 'Unknown',
        status: report['status']?.toString() ?? 'pending',
        detail: report['description']?.toString() ?? '',
      ));
    }

    if (mounted) {
      setState(() {
        _allCases = records;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _isLoading ? const Center(child: CircularProgressIndicator()) : _StaffHome(records: _allCases),
      _isLoading ? const Center(child: CircularProgressIndicator()) : _StaffHome(records: _allCases),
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
            const Expanded(child: _StatCard(value: 0, label: 'activeCases')),
            const SizedBox(width: 10),
            const Expanded(
              child: _StatCard(value: 0, label: 'matchesToReview'),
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
              onTap: () {},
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

class CasesScreen extends StatelessWidget {
  const CasesScreen({
    super.key,
    this.searchMode = false,
    this.records = const [],
  });
  final bool searchMode;
  final List<CaseRecord> records;

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: searchMode ? 'searchCases' : 'myReports',
            subtitle: searchMode ? 'searchCasesSubtitle' : 'reportsSubtitle',
          ),
          const SizedBox(height: 24),
          if (searchMode) ...[
            TextField(
              decoration: InputDecoration(
                hintText: context.l10n.tr('caseSearchHint'),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 18),
          ],
          CasesContent(
            title: searchMode ? 'searchResults' : 'recentCases',
            showHeader: false,
            records: records,
          ),
        ],
      ),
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
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          record.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      StatusPill(record.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(record.id, style: Theme.of(context).textTheme.bodySmall),
                  if (record.detail.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      record.detail,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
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
            context.l10n.tr('mapRealDataSubtitle'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
        ],
        MapCanvas(height: 400, markers: points),
        if (points.isEmpty) ...[
          const SizedBox(height: 18),
          const EmptyState(
            title: 'noMapLocations',
            message: 'mapEmptyMessage',
            icon: Icons.location_off_outlined,
          ),
        ] else
          for (final point in points) ...[
            const SizedBox(height: 10),
            ActionTile(
              icon: point.icon,
              title: point.title,
              subtitle: point.subtitle,
              iconColor: point.color,
              onTap: () {},
            ),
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
  });
  final double height;
  final ValueChanged<LatLng>? onPositionSelected;
  final List<MapPoint> markers;

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends State<MapCanvas> {
  static const _tileUrl = String.fromEnvironment(
    'OSM_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );
  static const _neutralCenter = LatLng(0, 0);
  LatLng? selectedPoint;

  @override
  Widget build(BuildContext context) {
    final mapMarkers = [
      for (final point in widget.markers)
        Marker(
          point: point.position,
          width: 46,
          height: 46,
          child: _MapMarker(icon: point.icon, color: point.color),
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
        child: FlutterMap(
          options: MapOptions(
            initialCenter: widget.markers.isEmpty
                ? _neutralCenter
                : widget.markers.first.position,
            initialZoom: widget.markers.isEmpty ? 2 : 15,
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
      ),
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

class HelpCentresScreen extends StatelessWidget {
  const HelpCentresScreen({super.key, this.centres = const []});
  final List<MapPoint> centres;

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'nearbyHelpCentres',
            subtitle: 'helpCentresFromServer',
          ),
          const SizedBox(height: 24),
          MapCanvas(height: 250, markers: centres),
          const SizedBox(height: 24),
          if (centres.isEmpty)
            const EmptyState(
              title: 'noHelpCentres',
              message: 'helpCentresEmptyMessage',
              icon: Icons.local_hospital_outlined,
            )
          else
            for (final centre in centres) ...[
              ActionTile(
                icon: centre.icon,
                title: centre.title,
                subtitle: centre.subtitle,
                onTap: () {},
              ),
              const SizedBox(height: 10),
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
          key: const Key('profile-settings'),
          icon: Icons.settings_outlined,
          title: 'settings',
          onTap: () => openScreen(context, const SettingsScreen()),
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
          key: const Key('profile-notifications'),
          icon: Icons.notifications_none_rounded,
          title: 'caseNotifications',
          onTap: () => openScreen(context, const NotificationsScreen()),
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
  const MembersScreen({super.key, this.initialMembers = const []});
  final List<FamilyMember> initialMembers;

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  late final List<FamilyMember> members = [...widget.initialMembers];

  Future<void> _addMember() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.tr('addFamilyMember')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: context.l10n.tr('memberName')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: Text(context.l10n.tr('add')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || name == null || name.isEmpty) return;
    setState(() => members.add(FamilyMember(name: name)));
  }

  @override
  Widget build(BuildContext context) {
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
              ActionTile(
                icon: Icons.person_outline_rounded,
                title: member.name,
                subtitle: member.detail,
                onTap: () {},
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
