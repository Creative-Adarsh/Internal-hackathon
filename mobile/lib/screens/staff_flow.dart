import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';

class DepartmentCaseReviewScreen extends StatelessWidget {
  const DepartmentCaseReviewScreen({super.key, this.foundCase = false});

  final bool foundCase;

  @override
  Widget build(BuildContext context) {
    final name = foundCase ? 'Unknown child' : 'Mohan Lal';
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: foundCase ? 'Found person review' : 'Active case review',
            subtitle: foundCase
                ? 'Found report FOUND-441'
                : 'Case ID KC-2026-08312',
            badge: StatusPill(
              foundCase ? 'FOUND' : 'MISSING',
              color: foundCase ? AppColors.green : AppColors.red,
              background: foundCase ? AppColors.greenSoft : AppColors.redSoft,
            ),
          ),
          const SizedBox(height: 26),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: foundCase
                          ? AppColors.greenSoft
                          : AppColors.orangeSoft,
                      foregroundColor: foundCase
                          ? AppColors.green
                          : AppColors.orange,
                      child: Text(
                        name.substring(0, 1),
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
                            name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            foundCase ? 'Approx. age 8' : 'Age 71 · Male',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _CaseDetail(
                  label: foundCase ? 'Found location' : 'Last seen location',
                  value: foundCase
                      ? 'Sector 8 assistance point'
                      : 'Sangam Area, Prayagraj',
                ),
                const SizedBox(height: 18),
                _CaseDetail(
                  label: 'Approximate time',
                  value: foundCase ? 'Today · 12:18 PM' : 'Today · 10:42 AM',
                ),
                const SizedBox(height: 18),
                _CaseDetail(
                  label: 'Other details',
                  value: foundCase
                      ? 'Blue jacket, carrying a red water bottle.'
                      : 'White kurta, grey sweater, walking stick.',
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
                Icon(Icons.auto_awesome_rounded, color: AppColors.navy),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Matching engine is comparing face, clothing, age range, and nearby locations.',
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
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Search possible matches',
            icon: Icons.person_search_rounded,
            onPressed: () => openScreen(context, const MatchReviewScreen()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Update case status',
            onPressed: () => _showStatusSheet(context),
          ),
        ],
      ),
    );
  }

  void _showStatusSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update case status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 18),
            ActionTile(
              icon: Icons.visibility_outlined,
              title: 'Keep active',
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 10),
            ActionTile(
              icon: Icons.check_circle_outline_rounded,
              title: 'Mark resolved',
              iconColor: AppColors.green,
              iconBackground: AppColors.greenSoft,
              onTap: () => openScreen(context, const CaseResolvedScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

class _CaseDetail extends StatelessWidget {
  const _CaseDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class MatchReviewScreen extends StatelessWidget {
  const MatchReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'Potential match',
            subtitle: 'Compare the missing and found records carefully.',
            badge: StatusPill(
              '92% similarity',
              color: AppColors.green,
              background: AppColors.greenSoft,
            ),
          ),
          const SizedBox(height: 28),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ComparisonCard(
                  kind: 'Missing',
                  initial: 'S',
                  name: 'Sarla Devi',
                  clothing: 'Orange saree',
                  location: 'Sector 7',
                  color: AppColors.orange,
                  background: AppColors.orangeSoft,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _ComparisonCard(
                  kind: 'Found',
                  initial: 'S',
                  name: 'Unknown woman',
                  clothing: 'Orange saree',
                  location: 'Sector 8',
                  color: AppColors.navy,
                  background: AppColors.blueSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SurfaceCard(
            color: AppColors.blueSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Why this match?',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Face similarity, clothing description, age range, and nearby location all align.',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _EvidenceRow(
            icon: Icons.face_retouching_natural_rounded,
            title: 'Face comparison',
            value: '92%',
          ),
          const SizedBox(height: 10),
          const _EvidenceRow(
            icon: Icons.checkroom_outlined,
            title: 'Clothing match',
            value: 'Strong',
          ),
          const SizedBox(height: 10),
          const _EvidenceRow(
            icon: Icons.location_on_outlined,
            title: 'Location distance',
            value: '1.4 km',
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Confirm identity',
            onPressed: () => openScreen(context, const ReunificationScreen()),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Not a match',
            danger: true,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Match rejected. Both cases remain active.'),
                ),
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({
    required this.kind,
    required this.initial,
    required this.name,
    required this.clothing,
    required this.location,
    required this.color,
    required this.background,
  });

  final String kind;
  final String initial;
  final String name;
  final String clothing;
  final String location;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusPill(kind, color: color, background: background),
          const SizedBox(height: 14),
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: background,
              foregroundColor: color,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            clothing,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          Text(
            location,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: AppColors.orangeSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.orange, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class ReunificationScreen extends StatelessWidget {
  const ReunificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'Reunification',
            subtitle:
                'Identity confirmed. Guide both parties to the safe meeting point.',
            badge: StatusPill(
              'IDENTITY VERIFIED',
              color: AppColors.green,
              background: AppColors.greenSoft,
            ),
          ),
          const SizedBox(height: 26),
          const MapCanvas(height: 250),
          const SizedBox(height: 20),
          const SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.handshake_outlined, color: AppColors.orange),
                    SizedBox(width: 10),
                    Text(
                      'Safe meeting point',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14),
                Text(
                  'Sector 7 Lost & Found Centre',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 5),
                Text(
                  'Next to Sangam Gate 3 · Staff desk A',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.directions_walk_rounded,
                      color: AppColors.navy,
                      size: 18,
                    ),
                    SizedBox(width: 7),
                    Text(
                      '8 min walk · 620 m',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ActionTile(
            icon: Icons.notifications_active_outlined,
            title: 'Family notified',
            subtitle: 'Aman Sharma received the meeting point.',
            iconColor: AppColors.green,
            iconBackground: AppColors.greenSoft,
            trailing: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.green,
            ),
            onTap: _noop,
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Mark person reunited',
            icon: Icons.volunteer_activism_rounded,
            onPressed: () => openScreen(context, const CaseResolvedScreen()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Call family contact',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Calling Aman Sharma…')),
            ),
          ),
        ],
      ),
    );
  }
}

void _noop() {}

class CaseResolvedScreen extends StatelessWidget {
  const CaseResolvedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      scrollable: false,
      child: Column(
        children: [
          const Spacer(flex: 2),
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: AppColors.greenSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.green,
              size: 38,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Person reunited',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Sarla Devi has safely reunited with her family.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),
          const SurfaceCard(
            child: Column(
              children: [
                Text(
                  'KC-2026-08341',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 8),
                StatusPill(
                  'RESOLVED',
                  color: AppColors.green,
                  background: AppColors.greenSoft,
                ),
                SizedBox(height: 18),
                Text(
                  'Resolved at Sector 7 Lost & Found Centre',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const Spacer(flex: 3),
          PrimaryButton(
            label: 'Back to staff dashboard',
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const StaffDashboard()),
              (_) => false,
            ),
          ),
        ],
      ),
    );
  }
}
