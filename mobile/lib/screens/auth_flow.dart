import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';
import '../services/auth_service.dart';
import 'package:provider/provider.dart';

class SaffronRoleSelectScreen extends StatelessWidget {
  const SaffronRoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return _SaffronPage(
      title: strings.appName,
      subtitle: strings.accessSubtitle,
      showBack: false,
      children: [
        Text(strings.continueAs, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          strings.choosePortal,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        _RoleCard(
          icon: Icons.groups_rounded,
          title: strings.family,
          subtitle: strings.familySubtitle,
          onTap: () => openScreen(context, const FamilyLoginScreen()),
        ),
        const SizedBox(height: 10),
        _RoleCard(
          icon: Icons.person_rounded,
          title: strings.individual,
          subtitle: strings.individualSubtitle,
          onTap: () => openScreen(context, const IndividualLoginScreen()),
        ),
        const SizedBox(height: 10),
        _RoleCard(
          icon: Icons.badge_rounded,
          title: strings.departmentOfficial,
          subtitle: strings.departmentSubtitle,
          onTap: () => openScreen(context, const DepartmentLoginScreen()),
        ),
        const SizedBox(height: 18),
        SurfaceCard(
          color: AppColors.orangeSoft,
          child: Text(
            strings.securityNotice,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class FamilyLoginScreen extends StatefulWidget {
  const FamilyLoginScreen({super.key});

  @override
  State<FamilyLoginScreen> createState() => _FamilyLoginScreenState();
}

class _FamilyLoginScreenState extends State<FamilyLoginScreen> {
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) return;
    
    final authService = context.read<AuthService>();
    final result = await authService.login(email, password);
    if (result == 'success' && mounted) {
      _openDashboard(context, const FamilyDashboard());
    } else if (result == 'verify' && mounted) {
      openScreen(context, OtpVerificationScreen(email: email, nextScreen: const FamilyDashboard()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('familyLogin'),
    subtitle: context.l10n.tr('familyLoginSubtitle'),
    children: [
      _SaffronField(
        controller: _phoneController,
        labelKey: 'registeredMobile',
        keyboardType: TextInputType.phone,
      ),
      _SaffronField(
        controller: _emailController,
        labelKey: 'familyIdOrEmail',
        keyboardType: TextInputType.emailAddress,
      ),
      _SaffronField(
        controller: _passwordController,
        labelKey: 'password', 
        obscureText: true
      ),
      PrimaryButton(
        label: 'logIn',
        onPressed: context.watch<AuthService>().isLoading ? null : _login,
      ),
      SecondaryButton(
        label: 'createFamilyAccount',
        onPressed: () => openScreen(context, const FamilySignUpScreen()),
      ),
      _ForgotPasswordButton(onPressed: () => _showRecoveryMessage(context)),
    ],
  );
}

class IndividualLoginScreen extends StatefulWidget {
  const IndividualLoginScreen({super.key});

  @override
  State<IndividualLoginScreen> createState() => _IndividualLoginScreenState();
}

class _IndividualLoginScreenState extends State<IndividualLoginScreen> {
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) return;
    
    final authService = context.read<AuthService>();
    final result = await authService.login(email, password);
    if (result == 'success' && mounted) {
      _openDashboard(context, const IndividualDashboard());
    } else if (result == 'verify' && mounted) {
      openScreen(context, OtpVerificationScreen(email: email, nextScreen: const IndividualDashboard()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('individualLogin'),
    subtitle: context.l10n.tr('individualLoginSubtitle'),
    children: [
      _SaffronField(
        controller: _phoneController,
        labelKey: 'mobileNumber',
        keyboardType: TextInputType.phone,
      ),
      _SaffronField(
        controller: _emailController,
        labelKey: 'emailAddress',
        keyboardType: TextInputType.emailAddress,
      ),
      _SaffronField(
        controller: _passwordController,
        labelKey: 'password', 
        obscureText: true
      ),
      PrimaryButton(
        label: 'logIn',
        onPressed: context.watch<AuthService>().isLoading ? null : _login,
      ),
      SecondaryButton(
        label: 'createIndividualAccount',
        onPressed: () => openScreen(context, const IndividualSignUpScreen()),
      ),
      _ForgotPasswordButton(onPressed: () => _showRecoveryMessage(context)),
    ],
  );
}

class DepartmentLoginScreen extends StatefulWidget {
  const DepartmentLoginScreen({super.key});

  @override
  State<DepartmentLoginScreen> createState() => _DepartmentLoginScreenState();
}

class _DepartmentLoginScreenState extends State<DepartmentLoginScreen> {
  final _idController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _idController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) return;
    
    final authService = context.read<AuthService>();
    final result = await authService.login(email, password);
    if (result == 'success' && mounted) {
      _openDashboard(context, const StaffDashboard());
    } else if (result == 'verify' && mounted) {
      openScreen(context, OtpVerificationScreen(email: email, nextScreen: const StaffDashboard()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('officialLogin'),
    subtitle: context.l10n.tr('officialLoginSubtitle'),
    children: [
      _SaffronField(
        controller: _idController,
        labelKey: 'officialId'
      ),
      _SaffronField(
        controller: _emailController,
        labelKey: 'departmentEmail',
        keyboardType: TextInputType.emailAddress,
      ),
      _SaffronField(
        controller: _passwordController,
        labelKey: 'password', 
        obscureText: true
      ),
      PrimaryButton(
        label: 'secureLogIn',
        onPressed: context.watch<AuthService>().isLoading ? null : _login,
      ),
      const SurfaceCard(
        color: AppColors.orangeSoft,
        child: _LocalizedBody('officialAccessNotice'),
      ),
    ],
  );
}

class FamilySignUpScreen extends StatelessWidget {
  const FamilySignUpScreen({super.key});

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('createFamilyAccount'),
    subtitle: context.l10n.tr('registerFamilyHead'),
    children: [
      const _SaffronField(labelKey: 'familyHeadName'),
      const _SaffronField(
        labelKey: 'mobileNumber',
        keyboardType: TextInputType.phone,
      ),
      const _SaffronField(
        labelKey: 'email',
        keyboardType: TextInputType.emailAddress,
      ),
      const _SaffronField(labelKey: 'createPassword', obscureText: true),
      PrimaryButton(
        label: 'continueLabel',
        onPressed: () => openScreen(context, const FamilyDetailsScreen()),
      ),
      SecondaryButton(
        label: 'backToFamilyLogin',
        onPressed: () => Navigator.maybePop(context),
      ),
    ],
  );
}

class FamilyDetailsScreen extends StatelessWidget {
  const FamilyDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('familyInformation'),
    subtitle: context.l10n.tr('familyInformationSubtitle'),
    children: [
      const _SaffronField(labelKey: 'familyGroupName'),
      const _SaffronField(
        labelKey: 'totalMembers',
        keyboardType: TextInputType.number,
      ),
      const _SaffronField(
        labelKey: 'emergencyContact',
        keyboardType: TextInputType.phone,
      ),
      const _SaffronField(labelKey: 'currentCampArea'),
      PrimaryButton(
        label: 'continueLabel',
        onPressed: () => openScreen(context, const AddFamilyMembersScreen()),
      ),
      SecondaryButton(
        label: 'back',
        onPressed: () => Navigator.maybePop(context),
      ),
    ],
  );
}

class AddFamilyMembersScreen extends StatefulWidget {
  const AddFamilyMembersScreen({super.key});

  @override
  State<AddFamilyMembersScreen> createState() => _AddFamilyMembersScreenState();
}

class _AddFamilyMembersScreenState extends State<AddFamilyMembersScreen> {
  final List<String> members = [];

  Future<void> _openMemberDialog({int? index}) async {
    final controller = TextEditingController(
      text: index == null ? '' : members[index],
    );
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          context.l10n.tr(
            index == null ? 'addFamilyMember' : 'editFamilyMember',
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: context.l10n.tr('memberName')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: Text(context.l10n.tr(index == null ? 'add' : 'save')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || result == null || result.isEmpty) return;
    setState(
      () => index == null ? members.add(result) : members[index] = result,
    );
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('addFamilyMembers'),
    subtitle: context.l10n.tr('addFamilyMembersSubtitle'),
    children: [
      if (members.isEmpty)
        const EmptyState(
          title: 'noFamilyMembers',
          message: 'addMembersEmptyMessage',
          icon: Icons.group_add_outlined,
        )
      else
        for (var index = 0; index < members.length; index++) ...[
          ActionTile(
            icon: Icons.person_outline_rounded,
            title: members[index],
            trailing: TextButton(
              onPressed: () => _openMemberDialog(index: index),
              child: Text(context.l10n.tr('edit')),
            ),
            onTap: () => _openMemberDialog(index: index),
          ),
          const SizedBox(height: 10),
        ],
      SecondaryButton(label: 'addAnotherMember', onPressed: _openMemberDialog),
      PrimaryButton(
        label: 'finishRegistration',
        onPressed: () => openScreen(context, const FamilyRegisteredScreen()),
      ),
    ],
  );
}

class FamilyRegisteredScreen extends StatelessWidget {
  const FamilyRegisteredScreen({super.key});

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('familyRegistered'),
    subtitle: context.l10n.tr('familyRegisteredSubtitle'),
    children: [
      const _SuccessPanel(
        titleKey: 'registrationComplete',
        messageKey: 'registrationCompleteMessage',
      ),
      PrimaryButton(
        label: 'goToFamilyDashboard',
        onPressed: () => _openDashboard(context, const FamilyDashboard()),
      ),
      SecondaryButton(
        label: 'addMembersLater',
        onPressed: () => _openDashboard(context, const FamilyDashboard()),
      ),
    ],
  );
}

class IndividualSignUpScreen extends StatefulWidget {
  const IndividualSignUpScreen({super.key});

  @override
  State<IndividualSignUpScreen> createState() => _IndividualSignUpScreenState();
}

class _IndividualSignUpScreenState extends State<IndividualSignUpScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    
    if (name.isEmpty || email.isEmpty || password.isEmpty) return;
    
    final authService = context.read<AuthService>();
    final result = await authService.register(
      fullName: name,
      email: email,
      phone: phone,
      password: password,
      role: 'individual',
    );
    if (result == 'success' && mounted) {
      openScreen(context, const IndividualPersonalDetailsScreen());
    } else if (result == 'verify' && mounted) {
      openScreen(context, OtpVerificationScreen(email: email, nextScreen: const IndividualPersonalDetailsScreen()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('createIndividualAccount'),
    subtitle: context.l10n.tr('createIndividualSubtitle'),
    children: [
      _SaffronField(
        controller: _nameController,
        labelKey: 'fullName'
      ),
      _SaffronField(
        controller: _phoneController,
        labelKey: 'mobileNumber',
        keyboardType: TextInputType.phone,
      ),
      _SaffronField(
        controller: _emailController,
        labelKey: 'email',
        keyboardType: TextInputType.emailAddress,
      ),
      _SaffronField(
        controller: _passwordController,
        labelKey: 'createPassword', 
        obscureText: true
      ),
      PrimaryButton(
        label: 'continueLabel',
        onPressed: context.watch<AuthService>().isLoading ? null : _register,
      ),
      SecondaryButton(
        label: 'backToLogin',
        onPressed: () => Navigator.maybePop(context),
      ),
    ],
  );
}

class IndividualPersonalDetailsScreen extends StatefulWidget {
  const IndividualPersonalDetailsScreen({super.key});

  @override
  State<IndividualPersonalDetailsScreen> createState() =>
      _IndividualPersonalDetailsScreenState();
}

class _IndividualPersonalDetailsScreenState
    extends State<IndividualPersonalDetailsScreen> {
  String? gender;
  bool photoSelected = false;

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('personalDetails'),
    subtitle: context.l10n.tr('personalDetailsSubtitle'),
    children: [
      const _SaffronField(labelKey: 'age', keyboardType: TextInputType.number),
      DropdownButtonFormField<String>(
        initialValue: gender,
        decoration: InputDecoration(labelText: context.l10n.tr('gender')),
        items: ['male', 'female', 'other']
            .map(
              (key) => DropdownMenuItem(
                value: key,
                child: Text(context.l10n.tr(key)),
              ),
            )
            .toList(),
        onChanged: (value) => setState(() => gender = value),
      ),
      const _SaffronField(labelKey: 'cityState'),
      const _SaffronField(
        labelKey: 'emergencyContact',
        keyboardType: TextInputType.phone,
      ),
      ActionTile(
        icon: photoSelected
            ? Icons.check_circle_rounded
            : Icons.add_a_photo_outlined,
        title: photoSelected ? 'photoSelected' : 'uploadProfilePhoto',
        subtitle: 'photoOptional',
        onTap: () => setState(() => photoSelected = true),
      ),
      PrimaryButton(
        label: 'completeRegistration',
        onPressed: () =>
            openScreen(context, const IndividualAccountCreatedScreen()),
      ),
    ],
  );
}

class IndividualAccountCreatedScreen extends StatelessWidget {
  const IndividualAccountCreatedScreen({super.key});

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('accountCreated'),
    subtitle: context.l10n.tr('accountCreatedSubtitle'),
    children: [
      const _SuccessPanel(
        titleKey: 'welcomeToApp',
        messageKey: 'accountReadyMessage',
      ),
      PrimaryButton(
        label: 'goToIndividualDashboard',
        onPressed: () => _openDashboard(context, const IndividualDashboard()),
      ),
      SecondaryButton(
        label: 'backToLogin',
        onPressed: () => Navigator.maybePop(context),
      ),
    ],
  );
}

class _SaffronPage extends StatelessWidget {
  const _SaffronPage({
    required this.title,
    required this.subtitle,
    required this.children,
    this.showBack = true,
  });
  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool showBack;

  @override
  Widget build(BuildContext context) => KumbhPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBack)
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        const SizedBox(height: 10),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 28),
        for (final child in children) ...[child, const SizedBox(height: 12)],
      ],
    ),
  );
}

class _SaffronField extends StatelessWidget {
  const _SaffronField({
    required this.labelKey,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
  });
  final String labelKey;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    obscureText: obscureText,
    decoration: InputDecoration(labelText: context.l10n.tr(labelKey)),
  );
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ActionTile(
    icon: icon,
    title: title,
    subtitle: subtitle,
    iconColor: AppColors.orange,
    iconBackground: AppColors.orangeSoft,
    onTap: onTap,
  );
}

class _SuccessPanel extends StatelessWidget {
  const _SuccessPanel({required this.titleKey, required this.messageKey});
  final String titleKey;
  final String messageKey;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 48,
          color: AppColors.green,
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.tr(titleKey),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.tr(messageKey),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    ),
  );
}

class _ForgotPasswordButton extends StatelessWidget {
  const _ForgotPasswordButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: TextButton(
      onPressed: onPressed,
      child: Text(context.l10n.tr('forgotPassword')),
    ),
  );
}

class _LocalizedBody extends StatelessWidget {
  const _LocalizedBody(this.keyName);
  final String keyName;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.tr(keyName),
    style: Theme.of(context).textTheme.bodySmall,
  );
}

void _showRecoveryMessage(BuildContext context) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(context.l10n.tr('recoverySent'))));
}

void _openDashboard(BuildContext context, Widget dashboard) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => dashboard),
    (_) => false,
  );
}

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({required this.email, required this.nextScreen, super.key});
  final String email;
  final Widget nextScreen;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _verify() async {
    final code = _otpController.text.trim();
    if (code.isEmpty) return;
    
    final authService = context.read<AuthService>();
    final success = await authService.verifyOtp(widget.email, code);
    if (success && mounted) {
      if (widget.nextScreen is IndividualPersonalDetailsScreen || widget.nextScreen is FamilyDetailsScreen) {
        openScreen(context, widget.nextScreen);
      } else {
        _openDashboard(context, widget.nextScreen);
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: 'Verify Email',
    subtitle: 'We sent a verification code to ${widget.email}',
    children: [
      _SaffronField(
        controller: _otpController,
        labelKey: 'OTP Code',
        keyboardType: TextInputType.number,
      ),
      PrimaryButton(
        label: 'Verify',
        onPressed: context.watch<AuthService>().isLoading ? null : _verify,
      ),
    ],
  );
}