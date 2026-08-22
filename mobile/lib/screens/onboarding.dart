import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';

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
            onPressed: () => openScreen(context, const RoleSelectionScreen()),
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

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How are you using\nKumbh Connect?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Choose the option that best fits you.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 44),
          _RoleCard(
            role: UserRole.individual,
            icon: Icons.person_outline_rounded,
            color: AppColors.navy,
            background: AppColors.blueSoft,
          ),
          const SizedBox(height: 20),
          _RoleCard(
            role: UserRole.family,
            icon: Icons.home_outlined,
            color: AppColors.orange,
            background: AppColors.orangeSoft,
          ),
          const SizedBox(height: 20),
          _RoleCard(
            role: UserRole.staff,
            icon: Icons.local_hospital_outlined,
            color: AppColors.green,
            background: AppColors.greenSoft,
          ),
          const SizedBox(height: 44),
          Center(
            child: TextButton.icon(
              onPressed: () => openScreen(context, const HelpCentresScreen()),
              icon: const Icon(Icons.support_agent_rounded, size: 18),
              label: const Text('Need help? Find a nearby help centre'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.icon,
    required this.color,
    required this.background,
  });

  final UserRole role;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: () => openScreen(context, AuthScreen(role: role)),
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 112,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 23),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        role.subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({required this.role, super.key});

  final UserRole role;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final phone = TextEditingController(text: '98765 43210');
  final credential = TextEditingController();
  bool otpSent = false;

  @override
  void dispose() {
    phone.dispose();
    credential.dispose();
    super.dispose();
  }

  void continueToDashboard() {
    final screen = switch (widget.role) {
      UserRole.family => const FamilyDashboard(),
      UserRole.individual => const IndividualDashboard(),
      UserRole.staff => const StaffDashboard(),
    };
    replaceWith(context, screen);
  }

  @override
  Widget build(BuildContext context) {
    final isStaff = widget.role == UserRole.staff;
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: '${widget.role.shortTitle} login',
            subtitle: isStaff
                ? 'Sign in with your authorized staff credentials.'
                : 'Welcome back. We’ll verify your mobile number.',
            badge: StatusPill(widget.role.shortTitle.toUpperCase()),
          ),
          const SizedBox(height: 36),
          if (isStaff) ...[
            LabeledField(
              label: 'Staff ID',
              controller: phone,
              hint: 'Enter staff ID',
              icon: Icons.badge_outlined,
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Password',
              controller: credential,
              hint: 'Enter password',
              icon: Icons.lock_outline_rounded,
              obscureText: true,
            ),
          ] else ...[
            LabeledField(
              label: 'Mobile number',
              controller: phone,
              keyboardType: TextInputType.phone,
              icon: Icons.phone_outlined,
            ),
            if (otpSent) ...[
              const SizedBox(height: 16),
              LabeledField(
                label: 'Verification code',
                controller: credential,
                hint: 'Enter 6-digit OTP',
                keyboardType: TextInputType.number,
                icon: Icons.verified_outlined,
              ),
            ],
          ],
          const SizedBox(height: 24),
          PrimaryButton(
            label: isStaff || otpSent
                ? 'Login securely'
                : 'Send verification code',
            onPressed: () {
              if (!isStaff && !otpSent) {
                setState(() => otpSent = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Demo OTP sent: use any 6 digits'),
                  ),
                );
              } else {
                continueToDashboard();
              }
            },
          ),
          if (!isStaff) ...[
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(child: Divider(color: AppColors.border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const Expanded(child: Divider(color: AppColors.border)),
              ],
            ),
            const SizedBox(height: 22),
            SecondaryButton(
              label:
                  'Create a new ${widget.role.shortTitle.toLowerCase()} account',
              onPressed: () =>
                  openScreen(context, RegistrationScreen(role: widget.role)),
            ),
          ],
          const SizedBox(height: 26),
          const SurfaceCard(
            color: AppColors.blueSoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: AppColors.navy, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your contact details are used only for case updates and reunification support.',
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
        ],
      ),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({required this.role, super.key});

  final UserRole role;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final city = TextEditingController();
  final groupName = TextEditingController();
  bool consent = true;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    city.dispose();
    groupName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final family = widget.role == UserRole.family;
    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: family ? 'Create family account' : 'Create your account',
            subtitle: family
                ? 'Set up your group before adding family members.'
                : 'Create a profile that can be used in emergency reports.',
            badge: const StatusPill('SIGN UP'),
          ),
          const SizedBox(height: 30),
          LabeledField(
            label: family ? 'Primary contact name' : 'Full name',
            controller: name,
            hint: 'Enter full name',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 15),
          LabeledField(
            label: 'Mobile number',
            controller: phone,
            hint: 'Enter mobile number',
            keyboardType: TextInputType.phone,
            icon: Icons.phone_outlined,
          ),
          const SizedBox(height: 15),
          if (family) ...[
            LabeledField(
              label: 'Family / group name',
              controller: groupName,
              hint: 'e.g. Sharma Family',
              icon: Icons.groups_outlined,
            ),
            const SizedBox(height: 15),
          ],
          LabeledField(
            label: 'Home city',
            controller: city,
            hint: 'Enter city',
            icon: Icons.location_city_outlined,
          ),
          const SizedBox(height: 14),
          CheckboxListTile(
            value: consent,
            onChanged: (value) => setState(() => consent = value ?? false),
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.orange,
            title: const Text(
              'I consent to use these details for safety, identification, and reunification support.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: family
                ? 'Continue to family details'
                : 'Complete registration',
            onPressed: consent
                ? () => openScreen(
                    context,
                    RegistrationSuccessScreen(role: widget.role),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class RegistrationSuccessScreen extends StatelessWidget {
  const RegistrationSuccessScreen({required this.role, super.key});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return KumbhPage(
      scrollable: false,
      child: Column(
        children: [
          const Spacer(flex: 2),
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              color: AppColors.greenSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.green,
              size: 36,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Account created',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 10),
          Text(
            'Welcome to Kumbh Connect. Your safety profile is ready.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 34),
          const SurfaceCard(
            child: Column(
              children: [
                Icon(
                  Icons.volunteer_activism_outlined,
                  color: AppColors.orange,
                  size: 32,
                ),
                SizedBox(height: 12),
                Text(
                  'You can now report a missing person, submit found-person information, and track case updates.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, height: 1.5),
                ),
              ],
            ),
          ),
          const Spacer(flex: 3),
          PrimaryButton(
            label: 'Go to ${role.shortTitle} dashboard',
            onPressed: () {
              final screen = role == UserRole.family
                  ? const FamilyDashboard()
                  : const IndividualDashboard();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => screen),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
