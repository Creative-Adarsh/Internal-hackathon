import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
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
            context.l10n.appName,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.tagline,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.muted),
          ),
          const Spacer(flex: 5),
          PrimaryButton(
            label: context.l10n.getStarted,
            onPressed: () => openScreen(context, const LanguageScreen()),
          ),
          const SizedBox(height: 14),
          TextButton(
            key: const Key('language-selector'),
            onPressed: () => openScreen(context, const LanguageScreen()),
            child: Text(
              '${AppLanguages.english.nativeName}  ·  ${AppLanguages.hindi.nativeName}',
              style: const TextStyle(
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

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedCode = Localizations.localeOf(context).languageCode;
    final strings = context.l10n;
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: strings.chooseLanguage,
            subtitle: strings.changeLanguageLater,
          ),
          const SizedBox(height: 34),
          _LanguageChoice(
            key: const Key('language-en'),
            language: AppLanguages.english,
            selected: selectedCode == AppLanguages.english.locale.languageCode,
            onTap: () => AppLocaleScope.of(
              context,
            ).onLocaleChanged(AppLanguages.english.locale),
          ),
          const SizedBox(height: 12),
          _LanguageChoice(
            key: const Key('language-hi'),
            language: AppLanguages.hindi,
            selected: selectedCode == AppLanguages.hindi.locale.languageCode,
            onTap: () => AppLocaleScope.of(
              context,
            ).onLocaleChanged(AppLanguages.hindi.locale),
          ),
          const SizedBox(height: 12),
          _LanguageChoice(
            key: const Key('language-mr'),
            language: AppLanguages.marathi,
            selected: selectedCode == AppLanguages.marathi.locale.languageCode,
            onTap: () => AppLocaleScope.of(
              context,
            ).onLocaleChanged(AppLanguages.marathi.locale),
          ),
          const SizedBox(height: 12),
          _LanguageChoice(
            key: const Key('language-bn'),
            language: AppLanguages.bengali,
            selected: selectedCode == AppLanguages.bengali.locale.languageCode,
            onTap: () => AppLocaleScope.of(
              context,
            ).onLocaleChanged(AppLanguages.bengali.locale),
          ),
          const SizedBox(height: 42),
          PrimaryButton(
            label: strings.continueLabel,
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
    super.key,
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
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
                  language.nativeName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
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
