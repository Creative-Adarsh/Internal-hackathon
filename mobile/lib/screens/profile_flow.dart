import 'package:flutter/material.dart';

import '../widgets/app_widgets.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ProfileDestinationScreen(
    titleKey: 'editProfile',
    messageKey: 'editProfilePlaceholder',
    icon: Icons.manage_accounts_outlined,
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ProfileDestinationScreen(
    titleKey: 'settings',
    messageKey: 'settingsPlaceholder',
    icon: Icons.settings_outlined,
  );
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ProfileDestinationScreen(
    titleKey: 'caseNotifications',
    messageKey: 'notificationsPlaceholder',
    icon: Icons.notifications_none_rounded,
  );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ProfileDestinationScreen(
    titleKey: 'privacy',
    messageKey: 'privacyPlaceholder',
    icon: Icons.privacy_tip_outlined,
  );
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ProfileDestinationScreen(
    titleKey: 'helpSupport',
    messageKey: 'helpSupportPlaceholder',
    icon: Icons.support_agent_outlined,
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ProfileDestinationScreen(
    titleKey: 'aboutApp',
    messageKey: 'aboutPlaceholder',
    icon: Icons.info_outline_rounded,
  );
}

class _ProfileDestinationScreen extends StatelessWidget {
  const _ProfileDestinationScreen({
    required this.titleKey,
    required this.messageKey,
    required this.icon,
  });

  final String titleKey;
  final String messageKey;
  final IconData icon;

  @override
  Widget build(BuildContext context) => KumbhPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackHeader(title: titleKey),
        const SizedBox(height: 24),
        EmptyState(title: titleKey, message: messageKey, icon: icon),
      ],
    ),
  );
}
