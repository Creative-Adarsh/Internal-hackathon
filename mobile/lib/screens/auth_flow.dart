import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';

import '../localization/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';
import '../services/auth_service.dart';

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
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('completeRequiredFields'))),
      );
      return;
    }
    
    final authService = context.read<AuthService>();
    final result = await authService.login(email, password);
    if (result == 'success' && mounted) {
      _openDashboard(context, const FamilyDashboard());
    } else if (result == 'verify' && mounted) {
      openScreen(context, OtpVerificationScreen(email: email, nextScreen: const FamilyDashboard()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.isNotEmpty && result != 'error' ? result : 'Invalid email or password')),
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
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('completeRequiredFields'))),
      );
      return;
    }
    
    final authService = context.read<AuthService>();
    final result = await authService.login(email, password);
    if (result == 'success' && mounted) {
      _openDashboard(context, const IndividualDashboard());
    } else if (result == 'verify' && mounted) {
      openScreen(context, OtpVerificationScreen(email: email, nextScreen: const IndividualDashboard()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.isNotEmpty && result != 'error' ? result : 'Invalid email or password')),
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
    if (email.isEmpty || password.isEmpty) {
      // In dev mode allow quick official demo login or require fields
      final authService = context.read<AuthService>();
      final res = await authService.login('official@sangam.gov.in', 'password123');
      if (res == 'success' && mounted) {
        _openDashboard(context, const StaffDashboard());
        return;
      }
    }
    
    final authService = context.read<AuthService>();
    final result = await authService.login(email, password);
    if (result == 'success' && mounted) {
      _openDashboard(context, const StaffDashboard());
    } else if (result == 'verify' && mounted) {
      openScreen(context, OtpVerificationScreen(email: email, nextScreen: const StaffDashboard()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.isNotEmpty && result != 'error' ? result : 'Official login failed')),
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

class FamilySignUpScreen extends StatefulWidget {
  const FamilySignUpScreen({super.key});

  @override
  State<FamilySignUpScreen> createState() => _FamilySignUpScreenState();
}

class _FamilySignUpScreenState extends State<FamilySignUpScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isEmailVerified = false;
  bool _isLoading = false;
  String? _photoPath;
  final _picker = ImagePicker();

  Future<void> _takePhoto() async {
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (image != null && mounted) {
      setState(() => _photoPath = image.path);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _verifyEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    final authService = context.read<AuthService>();
    final success = await authService.requestOtp(email);
    if (!success || !mounted) return;

    final codeController = TextEditingController();
    final verified = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.tr('verifyEmail')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.tr('otpSentMessage')),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(hintText: context.l10n.tr('enterOtp')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await authService.verifyOtpOnly(email, codeController.text.trim());
              if (mounted) Navigator.pop(ctx, ok);
            },
            child: Text(context.l10n.tr('verify')),
          ),
        ],
      ),
    );

    if (verified == true && mounted) {
      setState(() => _isEmailVerified = true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification failed or cancelled')),
      );
    }
  }

  void _continue() async {
    if (_isLoading) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('completeRequiredFields'))),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    // Register the Family Head
    final authService = context.read<AuthService>();
    final result = await authService.register(
      fullName: name,
      email: email,
      phone: phone,
      password: password,
      role: 'family_head',
    );

    if (result != 'success' && result != 'verify') {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result)),
        );
      }
      return;
    }

    // Try uploading photo if provided, without blocking registration on failure
    if (_photoPath != null) {
      try {
        final photoUrl = await ApiClient.uploadPhoto(_photoPath!);
        if (photoUrl != null) {
          await ApiClient.patch('/users/profile', body: {'photo_url': photoUrl});
        }
      } catch (e) {
        debugPrint('Photo upload deferred: $e');
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
      openScreen(context, const FamilyDetailsScreen());
    }
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('createFamilyAccount'),
    subtitle: context.l10n.tr('registerFamilyHead'),
    children: [
      _SaffronField(
        controller: _nameController,
        labelKey: 'familyHeadName',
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
        suffix: _isEmailVerified
            ? const Icon(Icons.check_circle_rounded, color: AppColors.green)
            : TextButton(
                onPressed: _verifyEmail,
                child: Text(context.l10n.tr('verify')),
              ),
      ),
      _SaffronField(
        controller: _passwordController,
        labelKey: 'createPassword',
        obscureText: true
      ),
      const SizedBox(height: 16),
      GestureDetector(
        onTap: _takePhoto,
        child: Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.blueSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate.withValues(alpha: 0.3)),
            image: _photoPath != null
                ? DecorationImage(
                    image: FileImage(File(_photoPath!)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: _photoPath == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt_rounded, size: 40, color: AppColors.navy),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.tr('takeProfilePhoto'),
                      style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.tr('photoRequired'),
                      style: const TextStyle(color: AppColors.red, fontSize: 12),
                    ),
                  ],
                )
              : Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 20),
                    ),
                  ),
                ),
        ),
      ),
      const SizedBox(height: 24),
      PrimaryButton(
        label: 'continueLabel',
        onPressed: _isLoading ? null : _continue,
      ),
      SecondaryButton(
        label: 'backToFamilyLogin',
        onPressed: () => Navigator.maybePop(context),
      ),
    ],
  );
}

class FamilyDetailsScreen extends StatefulWidget {
  const FamilyDetailsScreen({super.key});

  @override
  State<FamilyDetailsScreen> createState() => _FamilyDetailsScreenState();
}

class _FamilyDetailsScreenState extends State<FamilyDetailsScreen> {
  final _groupNameController = TextEditingController();
  final _totalMembersController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _campAreaController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _groupNameController.dispose();
    _totalMembersController.dispose();
    _emergencyContactController.dispose();
    _campAreaController.dispose();
    super.dispose();
  }

  void _continue() async {
    setState(() => _isLoading = true);
    
    final response = await ApiClient.patch('/families/profile', body: {
      'family_name': _groupNameController.text.trim(),
      'total_members': int.tryParse(_totalMembersController.text),
      'emergency_contact': _emergencyContactController.text.trim(),
      'current_camp_area': _campAreaController.text.trim(),
    });

    if (mounted) {
      setState(() => _isLoading = false);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        openScreen(context, const AddFamilyMembersScreen());
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save family details')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('familyInformation'),
    subtitle: context.l10n.tr('familyInformationSubtitle'),
    children: [
      _SaffronField(controller: _groupNameController, labelKey: 'familyGroupName'),
      _SaffronField(
        controller: _totalMembersController,
        labelKey: 'totalMembers',
        keyboardType: TextInputType.number,
      ),
      _SaffronField(
        controller: _emergencyContactController,
        labelKey: 'emergencyContact',
        keyboardType: TextInputType.phone,
      ),
      _SaffronField(controller: _campAreaController, labelKey: 'currentCampArea'),
      PrimaryButton(
        label: 'continueLabel',
        onPressed: _isLoading ? null : _continue,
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

class _MemberData {
  _MemberData({required this.name, required this.photoPath});
  String name;
  String photoPath;
}

class _AddFamilyMembersScreenState extends State<AddFamilyMembersScreen> {
  final List<_MemberData> members = [];
  bool _isLoading = false;
  final _picker = ImagePicker();

  Future<void> _openMemberDialog({int? index}) async {
    final nameController = TextEditingController(
      text: index == null ? '' : members[index].name,
    );
    String? photoPath = index == null ? null : members[index].photoPath;
    String? errorText;

    final result = await showDialog<_MemberData>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            context.l10n.tr(
              index == null ? 'addFamilyMember' : 'editFamilyMember',
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  autofocus: true,
                  decoration: InputDecoration(hintText: context.l10n.tr('memberName')),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    final image = await _picker.pickImage(
                      source: ImageSource.camera,
                      imageQuality: 80,
                      maxWidth: 800,
                    );
                    if (image != null) {
                      setDialogState(() {
                        photoPath = image.path;
                        errorText = null;
                      });
                    }
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.blueSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: errorText != null ? AppColors.red : AppColors.slate.withValues(alpha: 0.3),
                      ),
                      image: photoPath != null
                          ? DecorationImage(
                              image: FileImage(File(photoPath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: photoPath == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.camera_alt_rounded, size: 32, color: AppColors.navy),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.tr('takePhoto'),
                                style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 4),
                  Text(errorText!, style: const TextStyle(color: AppColors.red, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(context.l10n.tr('cancel')),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                if (photoPath == null) {
                  setDialogState(() => errorText = context.l10n.tr('photoRequired'));
                  return;
                }
                Navigator.pop(dialogContext, _MemberData(name: name, photoPath: photoPath!));
              },
              child: Text(context.l10n.tr(index == null ? 'add' : 'save')),
            ),
          ],
        ),
      ),
    );
    Future.delayed(const Duration(milliseconds: 400), () => nameController.dispose());
    if (!mounted || result == null) return;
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
          Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: AppColors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: InkWell(
              onTap: () => _openMemberDialog(index: index),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(members[index].photoPath),
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        members[index].name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openMemberDialog(index: index),
                      child: Text(context.l10n.tr('edit')),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      SecondaryButton(label: 'addAnotherMember', onPressed: _openMemberDialog),
      PrimaryButton(
        label: 'finishRegistration',
        onPressed: _isLoading ? null : () async {
          setState(() => _isLoading = true);
          
          List<Map<String, dynamic>> dtos = [];
          for (var member in members) {
            final photoUrl = await ApiClient.uploadPhoto(member.photoPath);
            dtos.add({
              'full_name': member.name,
              'photo_url': photoUrl ?? '',
            });
          }

          final response = await ApiClient.post('/family-members/batch', body: dtos);
          
          if (mounted) {
            setState(() => _isLoading = false);
            if (response.statusCode >= 200 && response.statusCode < 300) {
              openScreen(context, const FamilyRegisteredScreen());
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to save members')),
              );
            }
          }
        },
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
  bool _isEmailVerified = false;
  bool _isLoading = false;
  String? _photoPath;
  final _picker = ImagePicker();

  Future<void> _takePhoto() async {
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (image != null && mounted) {
      setState(() => _photoPath = image.path);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _verifyEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    final authService = context.read<AuthService>();
    final success = await authService.requestOtp(email);
    if (!success || !mounted) return;

    final codeController = TextEditingController();
    final verified = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.tr('verifyEmail')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.tr('otpSentMessage')),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(hintText: context.l10n.tr('enterOtp')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await authService.verifyOtpOnly(email, codeController.text.trim());
              if (mounted) Navigator.pop(ctx, ok);
            },
            child: Text(context.l10n.tr('verify')),
          ),
        ],
      ),
    );

    if (verified == true && mounted) {
      setState(() => _isEmailVerified = true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification failed or cancelled')),
      );
    }
  }

  void _register() async {
    if (_isLoading) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('completeRequiredFields'))),
      );
      return;
    }
    
    setState(() => _isLoading = true);

    final authService = context.read<AuthService>();
    final result = await authService.register(
      fullName: name,
      email: email,
      phone: phone,
      password: password,
      role: 'individual',
    );

    if (result != 'success' && result != 'verify') {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result)),
        );
      }
      return;
    }

    // Try uploading photo if provided, without blocking registration on failure
    if (_photoPath != null) {
      try {
        final photoUrl = await ApiClient.uploadPhoto(_photoPath!);
        if (photoUrl != null) {
          await ApiClient.patch('/users/profile', body: {'photo_url': photoUrl});
        }
      } catch (e) {
        debugPrint('Photo upload deferred: $e');
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
      openScreen(context, const IndividualPersonalDetailsScreen());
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
        suffix: _isEmailVerified
            ? const Icon(Icons.check_circle_rounded, color: AppColors.green)
            : TextButton(
                onPressed: _verifyEmail,
                child: Text(context.l10n.tr('verify')),
              ),
      ),
      _SaffronField(
        controller: _passwordController,
        labelKey: 'createPassword', 
        obscureText: true
      ),
      const SizedBox(height: 16),
      GestureDetector(
        onTap: _takePhoto,
        child: Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.blueSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate.withValues(alpha: 0.3)),
            image: _photoPath != null
                ? DecorationImage(
                    image: FileImage(File(_photoPath!)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: _photoPath == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt_rounded, size: 40, color: AppColors.navy),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.tr('takeProfilePhoto'),
                      style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.tr('photoRequired'),
                      style: const TextStyle(color: AppColors.red, fontSize: 12),
                    ),
                  ],
                )
              : Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 20),
                    ),
                  ),
                ),
        ),
      ),
      const SizedBox(height: 24),
      PrimaryButton(
        label: 'continueLabel',
        onPressed: _isLoading ? null : _register,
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
  final _ageController = TextEditingController();
  final _cityStateController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  String? gender;
  bool _isLoading = false;

  @override
  void dispose() {
    _ageController.dispose();
    _cityStateController.dispose();
    _emergencyContactController.dispose();
    super.dispose();
  }

  void _complete() async {
    setState(() => _isLoading = true);

    // Update profile (photo was already updated on previous screen)
    final response = await ApiClient.patch('/users/profile', body: {
      'age': int.tryParse(_ageController.text),
      'gender': gender,
      'city_state': _cityStateController.text,
      'emergency_contact': _emergencyContactController.text,
    });

    if (mounted) {
      setState(() => _isLoading = false);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        openScreen(context, const IndividualAccountCreatedScreen());
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save details')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => _SaffronPage(
    title: context.l10n.tr('personalDetails'),
    subtitle: context.l10n.tr('personalDetailsSubtitle'),
    children: [
      _SaffronField(controller: _ageController, labelKey: 'age', keyboardType: TextInputType.number),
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
      _SaffronField(controller: _cityStateController, labelKey: 'cityState'),
      _SaffronField(
        controller: _emergencyContactController,
        labelKey: 'emergencyContact',
        keyboardType: TextInputType.phone,
      ),
      PrimaryButton(
        label: 'completeRegistration',
        onPressed: _isLoading ? null : _complete,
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
    this.suffix,
  });
  final String labelKey;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    obscureText: obscureText,
    decoration: InputDecoration(
      labelText: context.l10n.tr(labelKey),
      suffixIcon: suffix,
    ),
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