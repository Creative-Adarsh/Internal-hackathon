import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'onboarding.dart';
import 'report_flow.dart';
import 'staff_flow.dart';

class FamilyDashboard extends StatefulWidget {
  const FamilyDashboard({super.key});

  @override
  State<FamilyDashboard> createState() => _FamilyDashboardState();
}

class _FamilyDashboardState extends State<FamilyDashboard> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _FamilyHome(),
      const CasesContent(title: 'My family cases'),
      const MapContent(title: 'Family & help centre map'),
      const ProfileContent(
        name: 'Aman Sharma',
        role: 'Family account · 4 members',
      ),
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
  const _FamilyHome();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusPill(
          '4 members',
          color: AppColors.navy,
          background: AppColors.blueSoft,
        ),
        const SizedBox(height: 24),
        Text(
          'Good morning, Aman',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Your family is connected and ready.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 42),
        SurfaceCard(
          color: AppColors.orangeSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Someone is missing?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Create a report in under a minute.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => openScreen(
                  context,
                  const MissingDetailsScreen(isFamily: true),
                ),
                child: const Text(
                  'Report missing person',
                  style: TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle('Family members'),
        const SizedBox(height: 14),
        const Row(
          children: [
            Expanded(
              child: _MemberCard(
                initial: 'A',
                name: 'Aman',
                role: 'Head',
                color: AppColors.blueSoft,
                textColor: AppColors.navy,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _MemberCard(initial: 'N', name: 'Neha', role: 'Member'),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _MemberCard(initial: 'R', name: 'Rohit', role: 'Member'),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _MemberCard(initial: 'S', name: 'Sarla', role: 'Member'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(
          'Quick actions',
          trailing: TextButton(
            onPressed: () => openScreen(context, const MembersScreen()),
            child: const Text('Manage'),
          ),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.assignment_outlined,
          title: 'My reports',
          onTap: () => openScreen(context, const CasesScreen()),
        ),
        const SizedBox(height: 9),
        ActionTile(
          icon: Icons.map_outlined,
          title: 'Family map',
          onTap: () =>
              openScreen(context, const MapScreen(title: 'Family map')),
        ),
        const SizedBox(height: 9),
        ActionTile(
          icon: Icons.local_hospital_outlined,
          title: 'Help centres',
          onTap: () => openScreen(context, const HelpCentresScreen()),
        ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.initial,
    required this.name,
    required this.role,
    this.color = AppColors.orangeSoft,
    this.textColor = AppColors.orange,
  });

  final String initial;
  final String name;
  final String role;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 108,
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: color,
            foregroundColor: textColor,
            radius: 22,
            child: Text(
              initial,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            role,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class IndividualDashboard extends StatefulWidget {
  const IndividualDashboard({super.key});

  @override
  State<IndividualDashboard> createState() => _IndividualDashboardState();
}

class _IndividualDashboardState extends State<IndividualDashboard> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _IndividualHome(),
      const CasesContent(title: 'My reports'),
      const MapContent(title: 'Nearby help centres'),
      const ProfileContent(
        name: 'Ananya Verma',
        role: 'Individual safety profile',
      ),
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
        const StatusPill(
          'SAFETY PROFILE READY',
          color: AppColors.green,
          background: AppColors.greenSoft,
        ),
        const SizedBox(height: 24),
        Text(
          'Good morning, Ananya',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'What can we help you with today?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        const SurfaceCard(
          color: AppColors.blueSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick access',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Report missing people, share found-person information, and follow case status.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        ActionTile(
          icon: Icons.campaign_outlined,
          title: 'Report missing person',
          subtitle: 'Submit a new missing-person case.',
          iconColor: AppColors.orange,
          iconBackground: AppColors.orangeSoft,
          onTap: () => openScreen(context, const MissingDetailsScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.person_search_outlined,
          title: 'I found someone',
          subtitle: 'Share information about a person you found.',
          iconColor: AppColors.green,
          iconBackground: AppColors.greenSoft,
          onTap: () => openScreen(context, const FoundPersonScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.assignment_outlined,
          title: 'My reports',
          subtitle: 'Review your submitted cases.',
          onTap: () => openScreen(context, const CasesScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.local_hospital_outlined,
          title: 'Nearby help centres',
          subtitle: 'Open nearby support-centre information.',
          onTap: () => openScreen(context, const HelpCentresScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.search_rounded,
          title: 'Search cases',
          subtitle: 'Search by name or last-seen area.',
          onTap: () => openScreen(context, const CasesScreen(searchMode: true)),
        ),
      ],
    );
  }
}

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  int index = 1;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _StaffHome(),
      const _StaffHome(),
      const MapContent(title: 'Cases & help centres map'),
      const ProfileContent(
        name: 'Sector 7 Control Centre',
        role: 'Verified department account',
      ),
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
  const _StaffHome();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusPill(
          'Staff verified',
          color: AppColors.green,
          background: AppColors.greenSoft,
        ),
        const SizedBox(height: 24),
        Text(
          'Lost & Found Dashboard',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Sector 7 Control Centre',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 40),
        const Row(
          children: [
            Expanded(
              child: _StatCard(value: '18', label: 'Missing', detail: 'Active'),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _StatCard(value: '11', label: 'Found', detail: 'Today'),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                value: '7',
                label: 'Matches',
                detail: 'Review',
                accent: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        const SectionTitle('Priority cases'),
        const SizedBox(height: 12),
        _PriorityCase(
          name: 'Sarla Devi',
          id: 'KC-2026-08341',
          status: 'Possible match found',
          color: AppColors.orange,
          background: AppColors.orangeSoft,
          onTap: () => openScreen(context, const MatchReviewScreen()),
        ),
        const SizedBox(height: 12),
        _PriorityCase(
          name: 'Mohan Lal',
          id: 'KC-2026-08312',
          status: 'Missing · 42 min',
          color: AppColors.red,
          background: AppColors.redSoft,
          onTap: () => openScreen(context, const DepartmentCaseReviewScreen()),
        ),
        const SizedBox(height: 12),
        _PriorityCase(
          name: 'Child — unknown',
          id: 'FOUND-441',
          status: 'Needs identification',
          color: AppColors.navy,
          background: AppColors.blueSoft,
          onTap: () => openScreen(
            context,
            const DepartmentCaseReviewScreen(foundCase: true),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.detail,
    this.accent = false,
  });

  final String value;
  final String label;
  final String detail;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 106,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: accent ? AppColors.orange : AppColors.navy,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            detail,
            style: const TextStyle(fontSize: 10, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _PriorityCase extends StatelessWidget {
  const _PriorityCase({
    required this.name,
    required this.id,
    required this.status,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final String name;
  final String id;
  final String status;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      id,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(status, color: color, background: background),
            ],
          ),
        ),
      ),
    );
  }
}

class CasesScreen extends StatelessWidget {
  const CasesScreen({super.key, this.searchMode = false});

  final bool searchMode;

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: searchMode ? 'Search cases' : 'My reports',
            subtitle: searchMode
                ? 'Search public cases by name or last-seen area.'
                : 'Active and resolved reports in one place.',
          ),
          const SizedBox(height: 24),
          if (searchMode) ...[
            const TextField(
              decoration: InputDecoration(
                hintText: 'Name, case ID, or location',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 18),
          ],
          const CasesContent(title: 'Recent cases', showHeader: false),
        ],
      ),
    );
  }
}

class CasesContent extends StatelessWidget {
  const CasesContent({required this.title, super.key, this.showHeader = true});

  final String title;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Track active and resolved reports.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 28),
        ] else
          SectionTitle(title),
        if (!showHeader) const SizedBox(height: 14),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Sarla Devi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const StatusPill('Active'),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'KC-2026-08341',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
              const SizedBox(height: 12),
              const Text(
                'Team is comparing possible matches',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ravi Mehta',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusPill(
                    'Resolved',
                    color: AppColors.green,
                    background: AppColors.greenSoft,
                  ),
                ],
              ),
              SizedBox(height: 6),
              Text(
                'KC-2026-07294 · Reunited at Sector 4 help centre',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MapScreen extends StatelessWidget {
  const MapScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: title,
            subtitle: 'Live support points and last-known locations.',
          ),
          const SizedBox(height: 24),
          const MapContent(title: '', showHeader: false),
        ],
      ),
    );
  }
}

class MapContent extends StatelessWidget {
  const MapContent({required this.title, super.key, this.showHeader = true});

  final String title;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Tap a marker to view details.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
        ],
        const MapCanvas(height: 400),
        const SizedBox(height: 18),
        ActionTile(
          icon: Icons.local_hospital_outlined,
          title: 'Sector 7 Help Centre',
          subtitle: 'Open 24 hours · 350 m away',
          iconColor: AppColors.green,
          iconBackground: AppColors.greenSoft,
          onTap: _noop,
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.groups_outlined,
          title: 'Family meeting point',
          subtitle: 'Sangam Gate 3 · 620 m away',
          iconColor: AppColors.orange,
          iconBackground: AppColors.orangeSoft,
          onTap: _noop,
        ),
      ],
    );
  }
}

void _noop() {}

class MapCanvas extends StatefulWidget {
  const MapCanvas({super.key, this.height = 320, this.onPositionSelected});

  final double height;
  final ValueChanged<LatLng>? onPositionSelected;

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends State<MapCanvas> {
  static const _tileUrl = String.fromEnvironment(
    'OSM_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );
  static const _prayagraj = LatLng(25.4358, 81.8463);
  static const _helpCentre = LatLng(25.4328, 81.8498);
  static const _meetingPoint = LatLng(25.4386, 81.8429);

  LatLng? selectedPoint;

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[
      const Marker(
        point: _prayagraj,
        width: 46,
        height: 46,
        child: _MapMarker(
          icon: Icons.person_pin_circle_rounded,
          color: AppColors.orange,
        ),
      ),
      const Marker(
        point: _helpCentre,
        width: 46,
        height: 46,
        child: _MapMarker(
          icon: Icons.local_hospital_rounded,
          color: AppColors.green,
        ),
      ),
      const Marker(
        point: _meetingPoint,
        width: 46,
        height: 46,
        child: _MapMarker(icon: Icons.groups_rounded, color: AppColors.navy),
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
            initialCenter: _prayagraj,
            initialZoom: 15.2,
            minZoom: 4,
            maxZoom: 19,
            onTap: (_, point) {
              setState(() => selectedPoint = point);
              widget.onPositionSelected?.call(point);
            },
          ),
          children: [
            TileLayer(
              urlTemplate: _tileUrl,
              userAgentPackageName: 'org.kumbhconnect.mobile',
              maxNativeZoom: 19,
            ),
            MarkerLayer(markers: markers),
            SimpleAttributionWidget(
              source: const Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 10, color: AppColors.navy),
              ),
              onTap: () {
                launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                  mode: LaunchMode.externalApplication,
                );
              },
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
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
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
}

class HelpCentresScreen extends StatelessWidget {
  const HelpCentresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'Nearby help centres',
            subtitle: 'Official Lost & Found support around you.',
          ),
          const SizedBox(height: 24),
          const MapCanvas(height: 250),
          const SizedBox(height: 24),
          const SectionTitle('Closest centres'),
          const SizedBox(height: 12),
          ActionTile(
            icon: Icons.local_hospital_rounded,
            title: 'Sector 7 Control Centre',
            subtitle: '350 m · Open 24 hours',
            iconColor: AppColors.green,
            iconBackground: AppColors.greenSoft,
            trailing: const Icon(
              Icons.directions_outlined,
              color: AppColors.orange,
            ),
            onTap: () {},
          ),
          const SizedBox(height: 10),
          ActionTile(
            icon: Icons.local_hospital_rounded,
            title: 'Sangam Gate 3 Help Desk',
            subtitle: '620 m · Open until 11:00 PM',
            iconColor: AppColors.green,
            iconBackground: AppColors.greenSoft,
            trailing: const Icon(
              Icons.directions_outlined,
              color: AppColors.orange,
            ),
            onTap: () {},
          ),
          const SizedBox(height: 10),
          ActionTile(
            icon: Icons.local_police_outlined,
            title: 'Mobile assistance unit',
            subtitle: '1.1 km · Call for support',
            iconColor: AppColors.navy,
            iconBackground: AppColors.blueSoft,
            trailing: const Icon(Icons.call_outlined, color: AppColors.orange),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class ProfileContent extends StatelessWidget {
  const ProfileContent({required this.name, required this.role, super.key});

  final String name;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 24),
        SurfaceCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.blueSoft,
                foregroundColor: AppColors.navy,
                child: Text(
                  name.substring(0, 1),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(role, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.verified_rounded, color: AppColors.green),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ActionTile(
          icon: Icons.person_outline_rounded,
          title: 'Personal details',
          onTap: () {},
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.language_rounded,
          title: 'Language',
          subtitle: 'English',
          onTap: () => openScreen(context, const LanguageScreen()),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.notifications_none_rounded,
          title: 'Case notifications',
          onTap: () {},
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.logout_rounded,
          title: 'Sign out',
          iconColor: AppColors.red,
          iconBackground: AppColors.redSoft,
          onTap: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const SplashScreen()),
            (_) => false,
          ),
        ),
      ],
    );
  }
}

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'Family members',
            subtitle: 'View and manage registered family profiles.',
          ),
          const SizedBox(height: 24),
          for (final member in const [
            ('Aman Sharma', 'Head · 38 years'),
            ('Neha Sharma', 'Member · 35 years'),
            ('Rohit Sharma', 'Member · 15 years'),
            ('Sarla Devi', 'Member · 67 years'),
          ]) ...[
            ActionTile(
              icon: Icons.person_outline_rounded,
              title: member.$1,
              subtitle: member.$2,
              onTap: () {},
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Add family member',
            icon: Icons.person_add_alt_1_rounded,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
