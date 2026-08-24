import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../services/case_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';
import 'report_flow.dart';

class CaseDetailsScreen extends StatefulWidget {
  const CaseDetailsScreen({required this.caseRecord, super.key});
  final CaseRecord caseRecord;

  @override
  State<CaseDetailsScreen> createState() => _CaseDetailsScreenState();
}

class _CaseDetailsScreenState extends State<CaseDetailsScreen> {
  late CaseRecord _record;

  @override
  void initState() {
    super.initState();
    _record = widget.caseRecord;
  }

  void _shareCase() {
    final text = '🚨 *${_record.status.toUpperCase()} PERSON CASE* 🚨\n'
        '• Case ID: ${_record.id}\n'
        '• Name: ${_record.name}\n'
        '• Age/Gender: ${_record.age ?? 'N/A'}, ${_record.gender ?? 'N/A'}\n'
        '• Location: ${_record.location ?? 'Doon University / Sangam Area'}\n'
        '• Details: ${_record.description ?? _record.detail}\n'
        '• Emergency Contact: ${_record.emergencyContact ?? '+91 135 2533105'}\n\n'
        'Reported via Kumbh Connect / Sangam App.';

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.tr('caseShared')),
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openDirections() async {
    final lat = _record.latitude ?? HelpCentre.doonUniversity.latitude;
    final lng = _record.longitude ?? HelpCentre.doonUniversity.longitude;
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _callContact() async {
    final phone = _record.emergencyContact ?? HelpCentre.doonUniversity.phone;
    final clean = phone.replaceAll(' ', '');
    final uri = Uri.parse('tel:$clean');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _markAsReunited() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.tr('markAsReunited')),
        content: Text(
          'Are you sure you want to mark ${_record.name} (${_record.id}) as successfully reunited?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.tr('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.tr('confirm')),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await CaseService.instance.updateCaseStatus(_record.id, 'reunited');
      setState(() {
        _record = _record.copyWith(status: 'reunited');
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.tr('caseReunitedSuccess')),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'missing':
        return AppColors.red;
      case 'found':
        return AppColors.orange;
      case 'reunited':
      case 'resolved':
        return AppColors.green;
      default:
        return AppColors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final lat = _record.latitude ?? HelpCentre.doonUniversity.latitude;
    final lng = _record.longitude ?? HelpCentre.doonUniversity.longitude;
    final isReunited = _record.status.toLowerCase() == 'reunited';

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.navy),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.tr('caseDetails'),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 20,
                          ),
                    ),
                    Text(
                      _record.id,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate,
                          ),
                    ),
                  ],
                ),
              ),
              StatusPill(_record.status),
            ],
          ),
          const SizedBox(height: 20),

          // Main Person Profile Header Card
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: _getStatusColor(_record.status).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _getStatusColor(_record.status).withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _record.name.isNotEmpty
                              ? _record.name.characters.first.toUpperCase()
                              : '?',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: _getStatusColor(_record.status),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _record.name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontSize: 19,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              if (_record.age != null && _record.age!.isNotEmpty)
                                _TagBadge(
                                  icon: Icons.cake_outlined,
                                  text: '${_record.age} ${strings.tr('age')}',
                                ),
                              if (_record.gender != null && _record.gender!.isNotEmpty)
                                _TagBadge(
                                  icon: Icons.person_outline_rounded,
                                  text: _record.gender!,
                                ),
                              if (_record.relationship != null &&
                                  _record.relationship!.isNotEmpty)
                                _TagBadge(
                                  icon: Icons.family_restroom_rounded,
                                  text: _record.relationship!,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_record.memberId != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.orangeSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 14,
                          color: AppColors.orange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          strings.tr('registeredFamilyMember'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Divider(height: 24),
                _DetailRow(
                  label: strings.tr('lastSeenTime'),
                  value: _record.lastSeenTime ??
                      _record.createdAt?.toLocal().toString().split('.')[0] ??
                      strings.tr('notProvided'),
                ),
                if (_record.description != null &&
                    _record.description!.isNotEmpty) ...[
                  const Divider(height: 20),
                  _DetailRow(
                    label: strings.tr('identifyingDetails'),
                    value: _record.description!,
                  ),
                ] else if (_record.detail.isNotEmpty) ...[
                  const Divider(height: 20),
                  _DetailRow(
                    label: strings.tr('identifyingDetails'),
                    value: _record.detail,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Location & Interactive Mini-Map Preview
          SectionTitle(strings.tr('caseLocationMap')),
          const SizedBox(height: 10),
          SurfaceCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.place_rounded,
                      color: AppColors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _record.location ??
                            '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)} (Doon University Area)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 170,
                    child: MapCanvas(
                      height: 170,
                      markers: [
                        MapPoint(
                          position: LatLng(lat, lng),
                          title: _record.name,
                          subtitle: _record.location ?? 'Last Seen / Found Area',
                          color: _getStatusColor(_record.status),
                          icon: Icons.person_pin_circle_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _openDirections,
                    icon: const Icon(Icons.directions_rounded, size: 18),
                    label: Text(strings.tr('getDirectionsToLocation')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      side: const BorderSide(color: AppColors.navy, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Reporter & Contact Card
          SectionTitle(strings.tr('reporterDetails')),
          const SizedBox(height: 10),
          SurfaceCard(
            child: Column(
              children: [
                _DetailRow(
                  label: strings.tr('reporterName'),
                  value: _record.reporterName ??
                      (_record.isMyReport
                          ? 'Reported by You (Family Head)'
                          : 'Doon Centre Helpline'),
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _DetailRow(
                        label: strings.tr('emergencyContact'),
                        value: _record.emergencyContact ??
                            HelpCentre.doonUniversity.phone,
                      ),
                    ),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.greenSoft,
                        foregroundColor: AppColors.green,
                      ),
                      icon: const Icon(Icons.phone_rounded),
                      onPressed: _callContact,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Action Buttons
          if (!isReunited) ...[
            if (_record.isMyReport) ...[
              PrimaryButton(
                label: 'markAsReunited',
                icon: Icons.check_circle_rounded,
                onPressed: _markAsReunited,
              ),
              const SizedBox(height: 10),
            ] else ...[
              PrimaryButton(
                label: 'iFoundThisPerson',
                icon: Icons.person_search_rounded,
                onPressed: () {
                  openScreen(
                    context,
                    FoundPersonScreen(
                      matchedMissingReportId: _record.id,
                      initialName: _record.name,
                      initialPhotoUrl: _record.photoUrl,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
          ],
          SecondaryButton(
            label: 'shareCase',
            onPressed: _shareCase,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _TagBadge extends StatelessWidget {
  const _TagBadge({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.slate.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.navy),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}
