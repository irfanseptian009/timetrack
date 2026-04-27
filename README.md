# TimeTrack Pro – Job Photo Proof + Attendance Add-on

Photo-first Flutter app for field teams/UMKM. Core flow is job photo proof (timestamp + GPS + metadata) with offline local storage.

## Implemented (Current)

- Core Job Photo
	- Capture from camera or choose from gallery
	- Auto save timestamp + GPS + place name
	- Offline gallery with quick search (project/client/note/tag/location)
	- Photo detail metadata editor (project, client, tags, notes)
- Check-in / Check-out
	- Attendance moved as add-on menu
	- Working/off status and duration summary
- Reports
	- Export CSV + PDF + share
- Notifications
	- Optional reminder for attendance add-on
- Offline support (local-only)
	- Local persistence with Hive
	- No external API required
- Monetization
	- AdMob banner on Job Photo/Reports
	- Interstitial only on non-critical actions
	- Frequency cap + cooldown logic

## Tech Stack

- Flutter (stable)
- Riverpod
- Hive (local DB)
- Geolocator + Geocoding
- flutter_local_notifications + timezone
- Google Mobile Ads

## Architecture

Key folders under [lib](lib):

- [lib/core](lib/core)
	- Theme, constants, utility helpers, platform services
- [lib/data](lib/data)
	- Models, local datasource, repository layer
- [lib/features](lib/features)
	- Photos, attendance, reports, settings
- [lib/presentation](lib/presentation)
	- App shell
- [lib/widgets](lib/widgets)
	- Reusable UI components

## Setup

1. Install Flutter SDK and run:
	 - `flutter doctor`
2. Install dependencies:
	 - `flutter pub get`
3. Run app:
	 - `flutter run`

## AdMob Notes

- Current implementation uses Google test ad IDs.
- Replace with production IDs before release:
	- Android: [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)
	- iOS: [ios/Runner/Info.plist](ios/Runner/Info.plist)
	- Ad units: [lib/core/services/ad_service.dart](lib/core/services/ad_service.dart)

## Permissions

- Android permissions are configured in [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)
- iOS privacy descriptions are configured in [ios/Runner/Info.plist](ios/Runner/Info.plist)

## Next Milestones

- Watermark template (logo + timestamp + lokasi)
- Multi-select batch tagging & export
- Project/client master data + quick chips saat capture
- Backup/restore lokal (zip)
- Face capture/QR sebagai fitur tambahan
