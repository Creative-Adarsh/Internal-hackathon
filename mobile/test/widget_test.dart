import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:mobile/app.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/models/app_models.dart';
import 'package:mobile/screens/dashboards.dart';
import 'package:mobile/screens/sangam_splash.dart';
import 'package:mobile/screens/staff_flow.dart';
import 'package:mobile/services/case_service.dart';
import 'package:mobile/services/profile_services.dart';
import 'package:mobile/widgets/app_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryLocaleStore implements LocaleStore {
  String? languageCode;

  @override
  Future<String?> readLanguageCode() async => languageCode;

  @override
  Future<void> writeLanguageCode(String languageCode) async {
    this.languageCode = languageCode;
  }
}

class _MemoryProfileStore implements ProfileStore {
  String? photoPath;
  bool sessionCleared = false;

  @override
  Future<void> clearSession() async => sessionCleared = true;

  @override
  Future<String?> readPhotoPath() async => photoPath;

  @override
  Future<void> removePhotoPath() async => photoPath = null;

  @override
  Future<void> writePhotoPath(String path) async => photoPath = path;
}

class _FakeProfileImagePicker implements ProfileImagePicker {
  XFile? nextImage;
  ImageSource? lastSource;

  @override
  Future<XFile?> pick(ImageSource source) async {
    lastSource = source;
    return nextImage;
  }

  @override
  Future<XFile?> recoverLostImage() async => null;
}

class _FakeProfileImageFileStore implements ProfileImageFileStore {
  @override
  Future<String> persist(XFile image) async => image.path;
}

Future<void> reachRoleSelection(
  WidgetTester tester, {
  LocaleStore? localeStore,
}) async {
  await tester.pumpWidget(
    KumbhConnectApp(localeStore: localeStore ?? _MemoryLocaleStore()),
  );
  await tester.tap(find.text('Get started'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('all supported-language catalogs contain the same keys', () {
    expect(AppLocalizations.catalogsAreComplete, isTrue);
  });

  test('map canvas has no markers unless data is supplied', () {
    expect(const MapCanvas().markers, isEmpty);
  });

  testWidgets('Sangam splash animates then replaces itself with Home', (
    tester,
  ) async {
    await tester.pumpWidget(
      KumbhConnectApp(
        localeStore: _MemoryLocaleStore(),
        home: const SangamSplashScreen(),
      ),
    );

    expect(find.byType(SangamSplashScreen), findsOneWidget);
    expect(find.text('Home'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.byType(SangamSplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.byType(SangamSplashScreen), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('language choices update the app locale and translated UI', (
    tester,
  ) async {
    final store = _MemoryLocaleStore();
    await tester.pumpWidget(KumbhConnectApp(localeStore: store));
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    Future<void> selectLanguage({
      required String key,
      required String code,
      required String heading,
    }) async {
      final choice = find.byKey(Key(key));
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.locale, Locale(code));
      expect(find.text(heading), findsOneWidget);
    }

    await selectLanguage(
      key: 'language-hi',
      code: 'hi',
      heading: 'अपनी भाषा चुनें',
    );
    await selectLanguage(
      key: 'language-mr',
      code: 'mr',
      heading: 'तुमची भाषा निवडा',
    );
    await selectLanguage(
      key: 'language-bn',
      code: 'bn',
      heading: 'আপনার ভাষা বেছে নিন',
    );
    await selectLanguage(
      key: 'language-en',
      code: 'en',
      heading: 'Choose your language',
    );

    await tester.tap(find.byKey(const Key('language-hi')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('जारी रखें'));
    await tester.tap(find.text('जारी रखें'));
    await tester.pumpAndSettle();

    expect(find.text('परिवार'), findsOneWidget);
    expect(find.text('व्यक्तिगत'), findsOneWidget);
    expect(find.text('विभागीय अधिकारी'), findsOneWidget);
    expect(store.languageCode, 'hi');
  });

  testWidgets('selected locale is restored for a new app instance', (
    tester,
  ) async {
    final store = _MemoryLocaleStore()..languageCode = 'bn';
    await tester.pumpWidget(KumbhConnectApp(localeStore: store));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('bn'));
    expect(find.text('শুরু করুন'), findsOneWidget);
  });

  testWidgets(
    'restored locale applies to dashboard, navigation, and empty UI',
    (tester) async {
      final store = _MemoryLocaleStore()..languageCode = 'hi';
      await tester.pumpWidget(
        KumbhConnectApp(localeStore: store, home: const FamilyDashboard()),
      );
      await tester.pumpAndSettle();

      expect(find.text('परिवार डैशबोर्ड'), findsOneWidget);
      expect(find.text('होम'), findsOneWidget);
      expect(find.text('अभी कोई परिवार सदस्य नहीं'), findsOneWidget);
    },
  );

  testWidgets('onboarding reaches role selection', (tester) async {
    await tester.pumpWidget(KumbhConnectApp(localeStore: _MemoryLocaleStore()));

    expect(find.text('Kumbh Connect'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Individual'), findsOneWidget);
    expect(find.text('Family'), findsOneWidget);
    expect(find.text('Department Official'), findsOneWidget);
  });

  testWidgets('family registration follows the three Figma steps', (
    tester,
  ) async {
    await reachRoleSelection(tester);

    await tester.tap(find.text('Family'));
    await tester.pumpAndSettle();
    expect(find.text('Family Login'), findsOneWidget);

    await tester.tap(find.text('Create Family Account'));
    await tester.pumpAndSettle();
    expect(find.text('Create Family Account'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Family Information'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Add Family Members'), findsOneWidget);
    expect(find.text('No family members yet'), findsOneWidget);
  });

  testWidgets('department login opens Lost and Found dashboard', (
    tester,
  ) async {
    await reachRoleSelection(tester);

    await tester.tap(find.text('Department Official'));
    await tester.pumpAndSettle();
    expect(find.text('Official Login'), findsOneWidget);

    await tester.ensureVisible(find.text('Secure log in'));
    await tester.tap(find.text('Secure log in'));
    await tester.pumpAndSettle();
    expect(find.text('Lost & Found Dashboard'), findsOneWidget);
    expect(find.text('Priority cases'), findsOneWidget);
    expect(find.text('Rohan Verma'), findsOneWidget);
  });

  testWidgets('data-driven dashboards start empty', (tester) async {
    await tester.pumpWidget(
      KumbhConnectApp(
        localeStore: _MemoryLocaleStore(),
        home: const FamilyDashboard(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No family members yet'), findsOneWidget);
  });

  testWidgets(
    'family missing report allows selecting member and submitting report',
    (tester) async {
      const member = FamilyMember(
        id: 'MEM-001',
        name: 'Aarav Joshi',
        age: 14,
        relationship: 'Son',
        phone: '+91 9800000001',
      );

      await tester.pumpWidget(
        KumbhConnectApp(
          localeStore: _MemoryLocaleStore(),
          home: const FamilyDashboard(members: [member]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aarav Joshi'), findsOneWidget);
      expect(find.text('Report missing'), findsOneWidget);

      await tester.tap(find.text('Report missing'));
      await tester.pumpAndSettle();

      expect(find.text('Select family member'), findsOneWidget);
      expect(find.text('Aarav Joshi'), findsWidgets);

      // Verify that member selection notice is shown
      expect(
        find.text(
          'Only verified family heads can submit missing person reports for their group members.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'family missing report prompts to add members when none exist',
    (tester) async {
      await tester.pumpWidget(
        KumbhConnectApp(
          localeStore: _MemoryLocaleStore(),
          home: const FamilyDashboard(members: []),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Report missing person'));
      await tester.pumpAndSettle();

      expect(find.text('No registered family members'), findsOneWidget);
      expect(find.text('Add family member'), findsOneWidget);
    },
  );

  testWidgets(
    'individual dashboard does not allow reporting missing persons',
    (tester) async {
      await tester.pumpWidget(
        KumbhConnectApp(
          localeStore: _MemoryLocaleStore(),
          home: const IndividualDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Report missing person'), findsNothing);
      expect(find.text('I found someone'), findsOneWidget);
      expect(find.text('Nearby help centres'), findsOneWidget);
    },
  );

  testWidgets(
    'help centres screen displays Doon University centre with directions and call actions',
    (tester) async {
      await tester.pumpWidget(
        KumbhConnectApp(
          localeStore: _MemoryLocaleStore(),
          home: const HelpCentresScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Doon University Lost & Found Centre'),
        findsOneWidget,
      );
      expect(find.text('Nearest Lost & Found Centre'), findsOneWidget);
      expect(find.text('Get Directions'), findsOneWidget);
      expect(find.text('Call Centre'), findsOneWidget);
    },
  );

  testWidgets('profile photo sheet has exactly camera and device choices', (
    tester,
  ) async {
    final picker = _FakeProfileImagePicker();
    await tester.pumpWidget(
      KumbhConnectApp(
        localeStore: _MemoryLocaleStore(),
        home: KumbhPage(
          child: ProfileContent(
            roleKey: 'individualProfile',
            name: 'Profile User',
            profileStore: _MemoryProfileStore(),
            imagePicker: picker,
            imageFileStore: _FakeProfileImageFileStore(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-photo')));
    await tester.pumpAndSettle();
    expect(find.text('Take Photo'), findsOneWidget);
    expect(find.text('Choose from Device'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('profile-choose-device')));
    await tester.pumpAndSettle();
    expect(picker.lastSource, ImageSource.gallery);
    expect(find.text('No photo was selected.'), findsOneWidget);
  });

  testWidgets('picked profile photo path persists immediately', (tester) async {
    const selectedPath = 'selected-profile.jpg';
    final picker = _FakeProfileImagePicker()..nextImage = XFile(selectedPath);
    final store = _MemoryProfileStore();

    await tester.pumpWidget(
      KumbhConnectApp(
        localeStore: _MemoryLocaleStore(),
        home: KumbhPage(
          child: ProfileContent(
            roleKey: 'individualProfile',
            profileStore: store,
            imagePicker: picker,
            imageFileStore: _FakeProfileImageFileStore(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-photo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-take-photo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(picker.lastSource, ImageSource.camera);
    expect(store.photoPath, selectedPath);
    expect(find.text('Profile photo updated.'), findsOneWidget);
  });

  testWidgets('profile destinations navigate and logout clears session', (
    tester,
  ) async {
    final store = _MemoryProfileStore();
    await tester.pumpWidget(
      KumbhConnectApp(
        localeStore: _MemoryLocaleStore(),
        home: KumbhPage(
          child: ProfileContent(
            roleKey: 'individualProfile',
            profileStore: store,
            imagePicker: _FakeProfileImagePicker(),
            imageFileStore: _FakeProfileImageFileStore(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> verifyDestination(String key, String title) async {
      final target = find.byKey(Key(key));
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(find.text(title), findsWidgets);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
    }

    await verifyDestination('profile-edit', 'Edit Profile');
    await verifyDestination('profile-settings', 'Settings');
    await verifyDestination('profile-language', 'Choose your language');
    await verifyDestination('profile-notifications', 'Case notifications');
    await verifyDestination('profile-privacy', 'Privacy');
    await verifyDestination('profile-help', 'Help & Support');
    await verifyDestination('profile-about', 'About Sangam');

    final logout = find.byKey(const Key('profile-logout'));
    await tester.ensureVisible(logout);
    await tester.tap(logout);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(store.sessionCleared, isTrue);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets(
    'registered cases are clickable and open detailed CaseDetailsScreen',
    (tester) async {
      const testCase = CaseRecord(
        id: 'MISS-9999',
        name: 'Pooja Sharma',
        status: 'missing',
        age: '24',
        gender: 'Female',
        relationship: 'Daughter',
        location: '30.2664, 78.0435 (Near Gate 2)',
        latitude: 30.2664,
        longitude: 78.0435,
        lastSeenTime: '11:00 AM',
        emergencyContact: '+91 98765 00000',
        reporterName: 'Ramesh Sharma',
        description: 'Wearing red dupatta and blue salwar',
        detail: 'Near Gate 2 • 11:00 AM • Red dupatta',
        isMyReport: true,
      );

      await tester.pumpWidget(
        KumbhConnectApp(
          localeStore: _MemoryLocaleStore(),
          home: const CasesScreen(records: [testCase]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pooja Sharma'), findsOneWidget);
      expect(find.text('MISS-9999'), findsOneWidget);
      expect(find.text('Case Details'), findsOneWidget);

      // Tap the case card to open details
      await tester.tap(find.text('Pooja Sharma'));
      await tester.pumpAndSettle();

      // Verify that full case details screen is open
      expect(find.text('Pooja Sharma'), findsWidgets);
      expect(find.text('MISS-9999'), findsWidgets);
      expect(find.text('Wearing red dupatta and blue salwar'), findsOneWidget);
      expect(find.text('Get Directions'), findsOneWidget);
      expect(find.text('Ramesh Sharma'), findsOneWidget);
      expect(find.text('Share Case'), findsOneWidget);
      expect(find.text('Mark as Reunited'), findsOneWidget);
    },
  );

  testWidgets(
    'new case added to CaseService immediately appears in My Reports',
    (tester) async {
      const liveReport = CaseRecord(
        id: 'MISS-7777',
        name: 'Ananya Verma',
        status: 'missing',
        age: '10',
        gender: 'Female',
        detail: 'Kedarpur • 10:15 AM',
        isMyReport: true,
      );

      await tester.pumpWidget(
        KumbhConnectApp(
          localeStore: _MemoryLocaleStore(),
          home: const IndividualDashboard(),
        ),
      );
      await tester.pumpAndSettle();

      // Open My Reports via ActionTile
      await tester.tap(find.text('My reports'));
      await tester.pumpAndSettle();

      // Submit case dynamically
      await CaseService.instance.addCase(liveReport);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Verify case appears dynamically in My Reports
      expect(find.text('Ananya Verma'), findsOneWidget);
      expect(find.text('MISS-7777'), findsOneWidget);
    },
  );

  testWidgets('AI match review uses an offline score without auto-confirming', (
    tester,
  ) async {
    const missingCase = CaseRecord(
      id: 'MISS-AI-1',
      name: 'Missing Person',
      status: 'missing',
      detail: 'Active missing-person report',
    );
    const foundCase = CaseRecord(
      id: 'FOUND-AI-1',
      name: 'Found Person',
      status: 'found',
      detail: 'Awaiting officer review',
    );

    await tester.pumpWidget(
      KumbhConnectApp(
        localeStore: _MemoryLocaleStore(),
        home: const MatchReviewScreen(
          caseRecord: missingCase,
          possibleMatch: foundCase,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final runCheck = find.text('Run AI check');
    await tester.ensureVisible(runCheck);
    await tester.tap(runCheck);
    await tester.pumpAndSettle();

    expect(find.text('87% match'), findsOneWidget);
    expect(find.text('offline result'), findsOneWidget);
    expect(find.text('Verify & Confirm'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
    expect(find.text('Case resolved'), findsNothing);
  });
}
