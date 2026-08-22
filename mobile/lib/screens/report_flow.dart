import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../localization/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';
import '../services/report_service.dart';
import 'package:provider/provider.dart';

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
  final name = TextEditingController();
  final age = TextEditingController();
  final description = TextEditingController();
  final time = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    description.dispose();
    time.dispose();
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

  void _continue() {
    if (name.text.trim().isEmpty || time.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('completeRequiredFields'))),
      );
      return;
    }
    final draft = MissingReportDraft(
      name: name.text.trim(),
      age: age.text.trim(),
      description: description.text.trim(),
      lastSeenTime: time.text.trim(),
      location: '',
    );
    openScreen(
      context,
      LastSeenLocationScreen(draft: draft, isFamily: widget.isFamily),
    );
  }

  @override
  Widget build(BuildContext context) => KumbhPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BackHeader(
          title: 'reportMissingPerson',
          subtitle: 'missingDetailsSubtitle',
          badge: StatusPill('stepOneOfThree'),
        ),
        const SizedBox(height: 28),
        LabeledField(
          label: 'fullName',
          controller: name,
          hint: 'missingNameHint',
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 15),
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
          label: 'identifyingDetails',
          controller: description,
          hint: 'identifyingDetailsHint',
          maxLines: 3,
        ),
        const SizedBox(height: 28),
        PrimaryButton(label: 'continueToLocation', onPressed: _continue),
      ],
    ),
  );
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
    openScreen(
      context,
      ReviewReportScreen(draft: widget.draft, isFamily: widget.isFamily),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = selectedPoint == null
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

class ReviewReportScreen extends StatefulWidget {
  const ReviewReportScreen({
    required this.draft,
    required this.isFamily,
    super.key,
  });
  final MissingReportDraft draft;
  final bool isFamily;

  @override
  State<ReviewReportScreen> createState() => _ReviewReportScreenState();
}

class _ReviewReportScreenState extends State<ReviewReportScreen> {
  void _submit() async {
    final reportService = context.read<ReportService>();
    final success = await reportService.createMissingReport(
      name: widget.draft.name,
      age: widget.draft.age,
      description: widget.draft.description,
      lastSeenTime: widget.draft.lastSeenTime,
      location: widget.draft.location,
    );

    if (success && mounted) {
      openScreen(
        context,
        CaseCreatedScreen(draft: widget.draft, isFamily: widget.isFamily),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('reportSubmissionFailed') ?? 'Failed to submit')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => KumbhPage(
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
              _ReviewRow(labelKey: 'fullName', value: widget.draft.name),
              const Divider(height: 26),
              _ReviewRow(
                labelKey: 'age',
                value: widget.draft.age.isEmpty
                    ? context.l10n.tr('notProvided')
                    : widget.draft.age,
              ),
              const Divider(height: 26),
              _ReviewRow(labelKey: 'lastSeenLocation', value: widget.draft.location),
              const Divider(height: 26),
              _ReviewRow(labelKey: 'lastSeenTime', value: widget.draft.lastSeenTime),
              const Divider(height: 26),
              _ReviewRow(
                labelKey: 'identifyingDetails',
                value: widget.draft.description.isEmpty
                    ? context.l10n.tr('notProvided')
                    : widget.draft.description,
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
          onPressed: context.watch<ReportService>().isLoading ? null : _submit,
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: 'editDetails',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );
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
    required this.isFamily,
    super.key,
    this.foundReport = false,
    this.caseId,
  });
  final MissingReportDraft draft;
  final bool isFamily;
  final bool foundReport;
  final String? caseId;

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
          onPressed: () => openScreen(context, const CasesScreen()),
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: isFamily ? 'backToFamily' : 'backToDashboard',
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

class FoundPersonScreen extends StatefulWidget {
  const FoundPersonScreen({super.key});

  @override
  State<FoundPersonScreen> createState() => _FoundPersonScreenState();
}

class _FoundPersonScreenState extends State<FoundPersonScreen> {
  final name = TextEditingController();
  final age = TextEditingController();
  final details = TextEditingController();
  LatLng? location;

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    details.dispose();
    super.dispose();
  }

  void _submit() async {
    if (name.text.trim().isEmpty || location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('completeFoundRequiredFields'))),
      );
      return;
    }
    final point = location!;
    final locationString = '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
    
    final reportService = context.read<ReportService>();
    final success = await reportService.createFoundReport(
      name: name.text.trim(),
      age: age.text.trim(),
      description: details.text.trim(),
      location: locationString,
    );

    if (success && mounted) {
      final draft = MissingReportDraft(
        name: name.text.trim(),
        age: age.text.trim(),
        description: details.text.trim(),
        lastSeenTime: TimeOfDay.now().format(context),
        location: locationString,
      );
      openScreen(
        context,
        CaseCreatedScreen(draft: draft, isFamily: false, foundReport: true),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to submit report')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => KumbhPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BackHeader(
          title: 'foundSomeone',
          subtitle: 'foundReportSubtitle',
          badge: StatusPill('foundReport'),
        ),
        const SizedBox(height: 28),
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
          height: 280,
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
        PrimaryButton(label: 'submitFoundReport', onPressed: context.watch<ReportService>().isLoading ? null : _submit),
      ],
    ),
  );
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
