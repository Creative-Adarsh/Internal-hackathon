# Kumbh Connect mobile frontend

Flutter implementation of the Kumbh Connect Figma UI and FigJam workflow.

## Included flows

- Language and user-role selection
- Individual, family/group, and authorized staff login/registration
- Individual and family dashboards
- Missing-person report: details, photo, time, map, review, and case creation
- Found-person report and current-location capture
- Case search and tracking
- Family member management and nearby help-centre maps
- Staff case queues, match review, identity confirmation, reunification, and resolution

The current implementation is frontend-only. Form submissions and case updates use local demo state and are ready to be connected to the NestJS API.

## Run

```sh
flutter pub get
flutter run
```

## Verify

```sh
dart format lib test
flutter analyze
flutter test
```

The entry point is `lib/main.dart`. Shared colors and typography are in `lib/theme/app_theme.dart`, while reusable UI elements are in `lib/widgets/app_widgets.dart`.
