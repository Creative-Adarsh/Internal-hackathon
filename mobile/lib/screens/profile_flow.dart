import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../localization/app_localizations.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyController = TextEditingController();
  final _ageController = TextEditingController();
  String? _gender;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final auth = context.read<AuthService>();
    _nameController.text = auth.currentUserEmail ?? '';
    _phoneController.text = auth.currentUserPhone ?? '';

    try {
      final res = await ApiClient.get('/users/me');
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _nameController.text = data['full_name']?.toString() ?? _nameController.text;
            _phoneController.text = data['phone']?.toString() ?? _phoneController.text;
            _emergencyController.text = data['emergency_contact']?.toString() ?? '';
            _ageController.text = data['age']?.toString() ?? '';
            _gender = data['gender']?.toString();
            _isLoading = false;
          });
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final body = {
        'full_name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'emergency_contact': _emergencyController.text.trim(),
        if (int.tryParse(_ageController.text.trim()) != null)
          'age': int.tryParse(_ageController.text.trim()),
        if (_gender != null) 'gender': _gender,
      };

      final res = await ApiClient.patch('/users/profile', body: body);
      if (mounted) {
        setState(() => _isSaving = false);
        if (res.statusCode == 200 || res.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.tr('profileUpdated'))),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update profile')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emergencyController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: strings.tr('editProfile'),
            subtitle: 'manageFamilyProfiles',
          ),
          const SizedBox(height: 24),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabeledField(
                    label: 'fullName',
                    controller: _nameController,
                    hint: 'enterPersonName',
                    icon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 14),
                  LabeledField(
                    label: 'mobileNumber',
                    controller: _phoneController,
                    hint: 'mobileNumber',
                    keyboardType: TextInputType.phone,
                    icon: Icons.phone_outlined,
                  ),
                  const SizedBox(height: 14),
                  LabeledField(
                    label: 'emergencyContact',
                    controller: _emergencyController,
                    hint: 'emergencyContact',
                    keyboardType: TextInputType.phone,
                    icon: Icons.contact_emergency_outlined,
                  ),
                  const SizedBox(height: 14),
                  LabeledField(
                    label: 'age',
                    controller: _ageController,
                    hint: 'approximateAge',
                    keyboardType: TextInputType.number,
                    icon: Icons.cake_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'saveChanges',
              icon: Icons.check_circle_outline_rounded,
              onPressed: _isSaving ? null : _save,
            ),
          ],
        ],
      ),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: strings.tr('privacyPolicyTitle'),
            subtitle: 'privacy',
            badge: const StatusPill('privacy', color: AppColors.navy, background: AppColors.blueSoft),
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            color: AppColors.blueSoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_rounded, color: AppColors.navy, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    strings.tr('privacyIntro'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _PolicyCard(
            icon: Icons.folder_shared_outlined,
            title: strings.tr('privacySection1Title'),
            body: strings.tr('privacySection1Body'),
          ),
          const SizedBox(height: 12),
          _PolicyCard(
            icon: Icons.lock_outline_rounded,
            title: strings.tr('privacySection2Title'),
            body: strings.tr('privacySection2Body'),
          ),
          const SizedBox(height: 12),
          _PolicyCard(
            icon: Icons.auto_delete_outlined,
            title: strings.tr('privacySection3Title'),
            body: strings.tr('privacySection3Body'),
          ),
          const SizedBox(height: 16),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.tr('termsTitle'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.tr('termsBody'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.orange, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: strings.tr('helpSupport'),
            subtitle: 'faqTitle',
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            color: AppColors.orangeSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.phone_in_talk_rounded, color: AppColors.orange, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        strings.tr('helplineNumber'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  strings.tr('helplineNotice'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionTitle('faqTitle'),
          const SizedBox(height: 12),
          _FaqCard(
            question: strings.tr('faq1Q'),
            answer: strings.tr('faq1A'),
          ),
          const SizedBox(height: 12),
          _FaqCard(
            question: strings.tr('faq2Q'),
            answer: strings.tr('faq2A'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _FaqCard extends StatefulWidget {
  const _FaqCard({required this.question, required this.answer});
  final String question;
  final String answer;

  @override
  State<_FaqCard> createState() => _FaqCardState();
}

class _FaqCardState extends State<_FaqCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.help_outline_rounded, color: AppColors.orange, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.question,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.muted,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Text(
                widget.answer,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;

    return KumbhPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BackHeader(
            title: strings.tr('aboutSangamTitle'),
            subtitle: 'aboutApp',
            badge: const StatusPill('v1.0.0', color: AppColors.orange, background: AppColors.orangeSoft),
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            color: AppColors.orangeSoft,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(Icons.diversity_1_rounded, color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sangam • सङ्गम',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.tr('aboutSangamTagline'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkMuted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _AboutPointCard(
            number: '1',
            icon: Icons.groups_rounded,
            title: strings.tr('aboutPoint1'),
          ),
          const SizedBox(height: 12),
          _AboutPointCard(
            number: '2',
            icon: Icons.face_retouching_natural_rounded,
            title: strings.tr('aboutPoint2'),
          ),
          const SizedBox(height: 12),
          _AboutPointCard(
            number: '3',
            icon: Icons.verified_user_rounded,
            title: strings.tr('aboutPoint3'),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              strings.tr('appVersion'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _AboutPointCard extends StatelessWidget {
  const _AboutPointCard({
    required this.number,
    required this.icon,
    required this.title,
  });

  final String number;
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.blueSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(icon, color: AppColors.navy, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
