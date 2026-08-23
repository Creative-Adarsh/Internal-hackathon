import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../services/case_service.dart';
import '../services/face_similarity_service.dart';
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

class MatchReviewScreen extends StatefulWidget {
  const MatchReviewScreen({super.key, this.caseRecord, this.possibleMatch});

  final CaseRecord? caseRecord;
  final CaseRecord? possibleMatch;

  @override
  State<MatchReviewScreen> createState() => _MatchReviewScreenState();
}

class _MatchReviewScreenState extends State<MatchReviewScreen> {
  FaceSimilarityResult? _aiResult;
  bool _checking = false;
  bool _rejected = false;

  CaseRecord? _findOppositeCase(CaseRecord selected) {
    if (widget.possibleMatch != null) return widget.possibleMatch;
    final selectedIsFound = selected.status.toLowerCase() == 'found';
    for (final record in CaseService.instance.allCases) {
      final recordIsFound = record.status.toLowerCase() == 'found';
      if (record.id != selected.id && recordIsFound != selectedIsFound) {
        return record;
      }
    }
    return null;
  }

  Future<void> _runAiCheck(
    CaseRecord? missingRecord,
    CaseRecord? foundRecord,
  ) async {
    if (_checking) return;
    setState(() => _checking = true);

    final result = await FaceSimilarityService.instance.compareWithFallback(
      missingCaseId: missingRecord?.id ?? 'missing-unavailable',
      foundCaseId: foundRecord?.id ?? 'found-unavailable',
      missingPhoto: missingRecord?.photoUrl,
      foundPhoto: foundRecord?.photoUrl,
    );
    if (!mounted) return;
    setState(() {
      _aiResult = result;
      _checking = false;
    });
  }

  void _rejectMatch() {
    setState(() => _rejected = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.tr('matchRejectedNotice'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.caseRecord;
    if (selected == null) {
      return const _StaffCasePage(titleKey: 'matchReview', caseRecord: null);
    }

    final opposite = _findOppositeCase(selected);
    final selectedIsFound = selected.status.toLowerCase() == 'found';
    final missingRecord = selectedIsFound ? opposite : selected;
    final foundRecord = selectedIsFound ? selected : opposite;

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'matchReview',
            subtitle: 'staffCaseReviewSubtitle',
          ),
          const SizedBox(height: 24),
          if (missingRecord != null) ...[
            const SectionTitle('missingPerson'),
            const SizedBox(height: 10),
            _CaseCard(record: missingRecord),
            const SizedBox(height: 18),
          ],
          if (foundRecord != null) ...[
            const SectionTitle('foundPerson'),
            const SizedBox(height: 10),
            _CaseCard(record: foundRecord),
            const SizedBox(height: 18),
          ],
          _AiPhotoSimilarityPanel(
            result: _aiResult,
            checking: _checking,
            onRun: () => _runAiCheck(missingRecord, foundRecord),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'verifyAndConfirm',
            icon: Icons.verified_user_outlined,
            onPressed: _rejected
                ? null
                : () => openScreen(
                    context,
                    ReunificationScreen(caseRecord: missingRecord ?? selected),
                  ),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: _rejected ? 'rejected' : 'rejectMatch',
            danger: true,
            onPressed: _rejected ? null : _rejectMatch,
          ),
        ],
      ),
    );
  }
}

class _AiPhotoSimilarityPanel extends StatelessWidget {
  const _AiPhotoSimilarityPanel({
    required this.result,
    required this.checking,
    required this.onRun,
  });

  final FaceSimilarityResult? result;
  final bool checking;
  final VoidCallback onRun;

  Color _scoreColor(double score) {
    if (score >= 75) return AppColors.green;
    if (score >= 50) return AppColors.orange;
    return AppColors.red;
  }

  @override
  Widget build(BuildContext context) {
    final score = result?.similarity.clamp(0, 100).toDouble();
    final scoreColor = score == null ? AppColors.navy : _scoreColor(score);

    return SurfaceCard(
      color: AppColors.blueSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.navy),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.tr('aiPhotoSimilarity'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (checking)
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          if (score != null) ...[
            const SizedBox(height: 20),
            Text(
              '${score.round()}% ${context.l10n.tr('matchLabel')}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: scoreColor,
                fontSize: 30,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: score / 100,
                minHeight: 10,
                color: scoreColor,
                backgroundColor: AppColors.border,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.tr('aiPossibleMatchNotice'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (result!.isOffline) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    color: AppColors.slate,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    context.l10n.tr('offlineResult'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 18),
          PrimaryButton(
            label: checking ? 'runningAiCheck' : 'runAiCheck',
            icon: Icons.face_retouching_natural_rounded,
            onPressed: checking ? null : onRun,
          ),
        ],
      ),
    );
  }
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
                CaseService.instance.updateCaseStatus(
                  caseRecord!.id,
                  'reunited',
                );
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
