import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'dashboards.dart';

class SaffronRoleSelectScreen extends StatelessWidget {
  const SaffronRoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'SAFFRON ACCESS',
      title: 'Kumbh Connect',
      subtitle: 'Secure access for pilgrims, families, and officials.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Continue as', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 5),
          Text(
            'Choose the portal that matches your role.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          _AccessRoleCard(
            icon: Icons.home_rounded,
            title: 'Family',
            subtitle:
                'Manage your registered group and missing-person reports.',
            onTap: () => openScreen(context, const FamilyLoginScreen()),
          ),
          const SizedBox(height: 12),
          _AccessRoleCard(
            icon: Icons.person_rounded,
            title: 'Individual',
            subtitle: 'Report, search, and track missing-person cases.',
            onTap: () => openScreen(context, const IndividualLoginScreen()),
          ),
          const SizedBox(height: 12),
          _AccessRoleCard(
            icon: Icons.badge_rounded,
            title: 'Department Official',
            subtitle: 'Review active cases and coordinate reunification.',
            onTap: () => openScreen(context, const DepartmentLoginScreen()),
          ),
          const SizedBox(height: 18),
          const SurfaceCard(
            color: Color(0xFFFFECD2),
            padding: EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: AppColors.orange, size: 18),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Your activity is protected. Department access is restricted to authorized officials.',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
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

class FamilyLoginScreen extends StatelessWidget {
  const FamilyLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'FAMILY',
      title: 'Family Login',
      subtitle: 'Sign in as the registered family head.',
      child: Column(
        children: [
          const _SaffronField(
            label: 'Registered mobile number',
            initialValue: '+91 9800000021',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Family ID or email',
            initialValue: 'kumbh.family@demo.in',
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Password',
            initialValue: 'kumbhconnect',
            obscureText: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Log In',
            onPressed: () => _openDashboard(context, const FamilyDashboard()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Create Family Account',
            onPressed: () => openScreen(context, const FamilySignUpScreen()),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _showRecovery(context),
              child: const Text('Forgot password?'),
            ),
          ),
        ],
      ),
    );
  }
}

class IndividualLoginScreen extends StatelessWidget {
  const IndividualLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'INDIVIDUAL',
      title: 'Individual Login',
      subtitle: 'For pilgrims, volunteers, and individual users.',
      child: Column(
        children: [
          const _SaffronField(
            label: 'Mobile number',
            initialValue: '+91 8700000048',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Email address',
            initialValue: 'user.demo@kumbh.in',
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Password',
            initialValue: 'kumbhconnect',
            obscureText: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Log In',
            onPressed: () =>
                _openDashboard(context, const IndividualDashboard()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Create Individual Account',
            onPressed: () =>
                openScreen(context, const IndividualSignUpScreen()),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _showRecovery(context),
              child: const Text('Forgot password?'),
            ),
          ),
        ],
      ),
    );
  }
}

class DepartmentLoginScreen extends StatelessWidget {
  const DepartmentLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'DEPARTMENT',
      title: 'Official Login',
      subtitle: 'Lost & Found control-desk access.',
      child: Column(
        children: [
          const _SaffronField(
            label: 'Official ID',
            initialValue: 'LF-PRY-2048',
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Department email',
            initialValue: 'desk.prayagraj@kumbh.in',
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Password',
            initialValue: 'secureaccess',
            obscureText: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Secure Log In',
            onPressed: () => _openDashboard(context, const StaffDashboard()),
          ),
          const SizedBox(height: 18),
          const SurfaceCard(
            color: Color(0xFFFFECD2),
            padding: EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.orange,
                  size: 18,
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Authorized officials only. Login activity is monitored for operational security.',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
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

class FamilySignUpScreen extends StatelessWidget {
  const FamilySignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'STEP 1 OF 3',
      title: 'Create Family Account',
      subtitle: 'Register the family head first.',
      child: Column(
        children: [
          const _SaffronField(
            label: 'Family head name',
            initialValue: 'Aman Sharma',
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Mobile number',
            initialValue: '+91 9800000021',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          const _SaffronField(label: 'Email', initialValue: 'family@demo.in'),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Create password',
            initialValue: 'kumbhconnect',
            obscureText: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Continue',
            onPressed: () => openScreen(context, const FamilyDetailsScreen()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Back to Family Login',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class FamilyDetailsScreen extends StatelessWidget {
  const FamilyDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'STEP 2 OF 3',
      title: 'Family Information',
      subtitle: 'Tell us about your family group.',
      child: Column(
        children: [
          const _SaffronField(
            label: 'Family / group name',
            initialValue: 'Sharma Family',
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Total members',
            initialValue: '6',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Emergency contact',
            initialValue: '+91 9810000040',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Current camp / area',
            initialValue: 'Sector 18, Kumbh Mela',
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Continue',
            onPressed: () =>
                openScreen(context, const AddFamilyMembersScreen()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Back',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class AddFamilyMembersScreen extends StatefulWidget {
  const AddFamilyMembersScreen({super.key});

  @override
  State<AddFamilyMembersScreen> createState() => _AddFamilyMembersScreenState();
}

class _AddFamilyMembersScreenState extends State<AddFamilyMembersScreen> {
  final members = <({String name, String detail})>[
    (name: 'Sita Sharma', detail: 'Age 50 · Mother'),
    (name: 'Aarya Sharma', detail: 'Age 24 · Son'),
  ];

  Future<void> addMember() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add family member'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.isNotEmpty && mounted) {
      setState(() => members.add((name: name, detail: 'Member profile')));
    }
  }

  Future<void> editMember(({String name, String detail}) member) async {
    final controller = TextEditingController(text: member.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit family member'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.isNotEmpty && mounted) {
      final index = members.indexOf(member);
      if (index >= 0) {
        setState(() => members[index] = (name: name, detail: member.detail));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'STEP 3 OF 3',
      title: 'Add Family Members',
      subtitle: 'Add profiles so reports can be submitted faster.',
      child: Column(
        children: [
          for (final member in members) ...[
            _MemberRegistrationCard(
              name: member.name,
              detail: member.detail,
              onEdit: () => editMember(member),
            ),
            const SizedBox(height: 12),
          ],
          SecondaryButton(label: '+  Add Another Member', onPressed: addMember),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Finish Registration',
            onPressed: () =>
                openScreen(context, const FamilyRegisteredScreen()),
          ),
        ],
      ),
    );
  }
}

class FamilyRegisteredScreen extends StatelessWidget {
  const FamilyRegisteredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'COMPLETE',
      title: 'Family Registered',
      subtitle: 'Your group is ready for Kumbh Connect.',
      child: Column(
        children: [
          const _SuccessPanel(
            title: 'Registration complete',
            description: 'Your family group is ready. You can report a registered member missing without re-entering their core details.',
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Go to Family Dashboard',
            onPressed: () => _openDashboard(context, const FamilyDashboard()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Add Members Later',
            onPressed: () => _openDashboard(context, const FamilyDashboard()),
          ),
        ],
      ),
    );
  }
}

class IndividualSignUpScreen extends StatelessWidget {
  const IndividualSignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'STEP 1 OF 2',
      title: 'Create Individual Account',
      subtitle: 'Set up your personal Kumbh Connect profile.',
      child: Column(
        children: [
          const _SaffronField(label: 'Full name', initialValue: 'Aruna Kumar'),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Mobile number',
            initialValue: '+91 9700000040',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Email',
            initialValue: 'aruna.demo@kumbh.in',
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Create password',
            initialValue: 'kumbhconnect',
            obscureText: true,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Continue',
            onPressed: () =>
                openScreen(context, const IndividualPersonalDetailsScreen()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Back to Login',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class IndividualPersonalDetailsScreen extends StatefulWidget {
  const IndividualPersonalDetailsScreen({super.key});

  @override
  State<IndividualPersonalDetailsScreen> createState() =>
      _IndividualPersonalDetailsScreenState();
}

class _IndividualPersonalDetailsScreenState
    extends State<IndividualPersonalDetailsScreen> {
  String gender = 'Male';
  bool photoAdded = false;

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'STEP 2 OF 2',
      title: 'Personal Details',
      subtitle: 'These details help in emergency identification.',
      child: Column(
        children: [
          const _SaffronField(
            label: 'Age',
            initialValue: '32',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Gender',
                style: TextStyle(
                  color: AppColors.orange,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: gender,
                items:
                    const ['Female', 'Male', 'Non-binary', 'Prefer not to say']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                onChanged: (value) => setState(() => gender = value ?? gender),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'City / state',
            initialValue: 'Dehradun, Uttarakhand',
          ),
          const SizedBox(height: 14),
          const _SaffronField(
            label: 'Emergency contact',
            initialValue: '+91 9900000020',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          Material(
            color: AppColors.orangeSoft,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => setState(() => photoAdded = true),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    Icon(
                      photoAdded
                          ? Icons.check_circle_rounded
                          : Icons.add_rounded,
                      color: photoAdded ? AppColors.green : AppColors.orange,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      photoAdded
                          ? 'Profile photo added'
                          : 'Upload profile photo',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Complete Registration',
            onPressed: () =>
                openScreen(context, const IndividualAccountCreatedScreen()),
          ),
        ],
      ),
    );
  }
}

class IndividualAccountCreatedScreen extends StatelessWidget {
  const IndividualAccountCreatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SaffronPage(
      badge: 'COMPLETE',
      title: 'Account Created',
      subtitle: 'Your individual profile is ready.',
      child: Column(
        children: [
          const _SuccessPanel(
            title: 'Welcome to Kumbh Connect',
            description: 'You can now report a missing person, submit a found-person report, and track case updates.',
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Go to Individual Dashboard',
            onPressed: () =>
                _openDashboard(context, const IndividualDashboard()),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Back to Login',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _SaffronPage extends StatelessWidget {
  const _SaffronPage({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String badge;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              decoration: const BoxDecoration(
                color: Color(0xFFF77E44),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: AppColors.orange,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .25,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccessRoleCard extends StatelessWidget {
  const _AccessRoleCard({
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
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.orange,
                        fontSize: 10,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.orange),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaffronField extends StatelessWidget {
  const _SaffronField({
    required this.label,
    required this.initialValue,
    this.keyboardType,
    this.obscureText = false,
  });

  final String label;
  final String initialValue;
  final TextInputType? keyboardType;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.orange,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: initialValue,
          keyboardType: keyboardType,
          obscureText: obscureText,
          decoration: const InputDecoration(isDense: true),
        ),
      ],
    );
  }
}

class _MemberRegistrationCard extends StatelessWidget {
  const _MemberRegistrationCard({
    required this.name,
    required this.detail,
    required this.onEdit,
  });

  final String name;
  final String detail;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,
            child: Text(
              name.substring(0, 1),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(color: AppColors.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: const Text('Edit')),
        ],
      ),
    );
  }
}

class _SuccessPanel extends StatelessWidget {
  const _SuccessPanel({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: AppColors.orange,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 18),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(description, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

void _openDashboard(BuildContext context, Widget dashboard) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => dashboard),
    (_) => false,
  );
}

void _showRecovery(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Password recovery instructions sent.')),
  );
}
