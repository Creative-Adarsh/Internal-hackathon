import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'auth_flow.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      scrollable: false,
      padding: const EdgeInsets.fromLTRB(30, 24, 30, 26),
      child: Column(
        children: [
          const Spacer(flex: 4),
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: AppColors.orangeSoft,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'ॐ',
                style: TextStyle(
                  color: AppColors.orange,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Kumbh Connect',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 10),
          Text(
            'Helping every pilgrim find their way back.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.muted),
          ),
          const Spacer(flex: 5),
          PrimaryButton(
            label: 'Get started',
            onPressed: () => openScreen(context, const LanguageScreen()),
          ),
          const SizedBox(height: 14),
          TextButton(
            key: const Key('language-selector'),
            onPressed: () => openScreen(context, const LanguageScreen()),
            child: const Text(
              'English  ·  हिंदी',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String selected = 'English';

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackHeader(
            title: 'Choose your language',
            subtitle: 'You can change this later from your profile.',
          ),
          const SizedBox(height: 34),
          _LanguageChoice(
            label: 'English',
            nativeLabel: 'English',
            selected: selected == 'English',
            onTap: () => setState(() => selected = 'English'),
          ),
          const SizedBox(height: 12),
          _LanguageChoice(
            label: 'Hindi',
            nativeLabel: 'हिंदी',
            selected: selected == 'Hindi',
            onTap: () => setState(() => selected = 'Hindi'),
          ),
          const SizedBox(height: 12),
          _LanguageChoice(
            label: 'Marathi',
            nativeLabel: 'मराठी',
            selected: selected == 'Marathi',
            onTap: () => setState(() => selected = 'Marathi'),
          ),
          const SizedBox(height: 12),
          _LanguageChoice(
            label: 'Bengali',
            nativeLabel: 'বাংলা',
            selected: selected == 'Bengali',
            onTap: () => setState(() => selected = 'Bengali'),
          ),
          const SizedBox(height: 42),
          PrimaryButton(
            label: 'Continue',
            onPressed: () =>
                openScreen(context, const SaffronRoleSelectScreen()),
          ),
        ],
      ),
    );
  }
}

class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice({
    required this.label,
    required this.nativeLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String nativeLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.orangeSoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: selected ? AppColors.orange : AppColors.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  nativeLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(width: 12),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? AppColors.orange : AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kept as a compatibility entry point for any existing deep links/tests.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) => const SaffronRoleSelectScreen();
}
