import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../services/case_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';

class DepartmentCaseReviewScreen extends StatelessWidget {
  const DepartmentCaseReviewScreen({
    super.key,
    this.caseRecord,
    this.foundCase = false,
  });

  final CaseRecord? caseRecord;
  final bool foundCase;

  @override
  Widget build(BuildContext context) => _StaffCasePage(
    titleKey: foundCase ? 'foundCaseReview' : 'missingCaseReview',
    caseRecord: caseRecord,
    action: caseRecord == null
        ? null
        : PrimaryButton(
            label: 'reviewPossibleMatches',
            onPressed: () =>
                openScreen(context, MatchReviewScreen(caseRecord: caseRecord)),
          ),
  );
}

class MatchReviewScreen extends StatelessWidget {
  const MatchReviewScreen({super.key, this.caseRecord});

  final CaseRecord? caseRecord;

  @override
  Widget build(BuildContext context) => _StaffCasePage(
    titleKey: 'matchReview',
    caseRecord: caseRecord,
    action: caseRecord == null
        ? null
        : PrimaryButton(
            label: 'startReunification',
            onPressed: () => openScreen(
              context,
              ReunificationScreen(caseRecord: caseRecord),
            ),
          ),
  );
}

class ReunificationScreen extends StatelessWidget {
  const ReunificationScreen({super.key, this.caseRecord});

  final CaseRecord? caseRecord;

  @override
  Widget build(BuildContext context) => KumbhPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BackHeader(
          title: 'reunification',
          subtitle: 'reunificationSubtitle',
        ),
        const SizedBox(height: 24),
        if (caseRecord == null)
          const EmptyState(
            title: 'noCaseSelected',
            message: 'selectRealCaseMessage',
            icon: Icons.link_off_rounded,
          )
        else ...[
          _CaseCard(record: caseRecord!),
          const SizedBox(height: 18),
          const MapCanvas(height: 280),
          const SizedBox(height: 18),
          const SurfaceCard(
            color: AppColors.blueSoft,
            child: _StaffLocalizedText('reunificationMapNotice'),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'markCaseResolved',
            onPressed: () {
              if (caseRecord != null) {
                CaseService.instance.updateCaseStatus(caseRecord!.id, 'reunited');
              }
              openScreen(context, CaseResolvedScreen(caseRecord: caseRecord));
            },
          ),
        ],
      ],
    ),
  );
}

class CaseResolvedScreen extends StatelessWidget {
  const CaseResolvedScreen({super.key, this.caseRecord});

  final CaseRecord? caseRecord;

  @override
  Widget build(BuildContext context) => KumbhPage(
    child: Column(
      children: [
        const SizedBox(height: 54),
        const Icon(
          Icons.check_circle_rounded,
          color: AppColors.green,
          size: 78,
        ),
        const SizedBox(height: 22),
        Text(
          context.l10n.tr('caseResolved'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.tr('caseResolvedMessage'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (caseRecord != null) ...[
          const SizedBox(height: 28),
          _CaseCard(record: caseRecord!),
        ],
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'backToStaffDashboard',
          onPressed: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const StaffDashboard()),
            (_) => false,
          ),
        ),
      ],
    ),
  );
}

class _StaffCasePage extends StatelessWidget {
  const _StaffCasePage({
    required this.titleKey,
    required this.caseRecord,
    this.action,
  });

  final String titleKey;
  final CaseRecord? caseRecord;
  final Widget? action;

  @override
  Widget build(BuildContext context) => KumbhPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackHeader(title: titleKey, subtitle: 'staffCaseReviewSubtitle'),
        const SizedBox(height: 24),
        if (caseRecord == null)
          const EmptyState(
            title: 'noCaseSelected',
            message: 'selectRealCaseMessage',
            icon: Icons.assignment_late_outlined,
          )
        else ...[
          _CaseCard(record: caseRecord!),
          if (action != null) ...[const SizedBox(height: 24), action!],
        ],
      ],
    ),
  );
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.record});
  final CaseRecord record;

  @override
  Widget build(BuildContext context) => SurfaceCard(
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
        const SizedBox(height: 8),
        Text(record.id, style: Theme.of(context).textTheme.bodySmall),
        if (record.detail.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(record.detail),
        ],
      ],
    ),
  );
}

class _StaffLocalizedText extends StatelessWidget {
  const _StaffLocalizedText(this.keyName);
  final String keyName;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.tr(keyName),
    style: const TextStyle(color: AppColors.navy),
  );
}
