# Kumbh Connect mobile frontend

Flutter implementation of the Kumbh Connect Figma UI and FigJam workflow.

## Included flows

- Language and saffron role selection
- Figma-matched family, individual, and department login/registration screens
- Individual and family dashboards
- Missing-person report: details, time, map, review, and case creation
- Found-person report and current-location capture
- Case search and tracking
- Family member management and live OpenStreetMap maps
- Family member management and live OpenStreetMap help-centre maps
- Staff case queues, match review, identity confirmation, reunification, and resolution

The current implementation is frontend-only. It contains no seeded profiles,
cases, centres, or map pins. Data-driven screens start empty and accept only
user input or records supplied by a future NestJS API integration.

## Map configuration

The app uses `flutter_map` with OpenStreetMap data, visible attribution, an
identifiable app user agent, and tap-to-place report pins. It starts with zero
markers. The default public tile endpoint is suitable for development. For a
high-traffic production deployment, provide a hosted or self-managed
OSM-compatible tile URL:

```sh
flutter run --dart-define=OSM_TILE_URL=https://your-tile-provider.example/{z}/{x}/{y}.png
```

Do not bulk-download or prefetch tiles from the public OpenStreetMap tile service.

## Map configuration

The app uses `flutter_map` with OpenStreetMap data, visible attribution, an identifiable app user agent, and tap-to-place report pins. The default public tile endpoint is suitable for development and hackathon demos. For a high-traffic production deployment, provide a hosted or self-managed OSM-compatible tile URL:

```sh
flutter run --dart-define=OSM_TILE_URL=https://your-tile-provider.example/{z}/{x}/{y}.png
```

Do not bulk-download or prefetch tiles from the public OpenStreetMap tile service.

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
