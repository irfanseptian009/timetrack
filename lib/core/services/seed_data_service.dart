import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/attendance_record.dart';
import '../../data/models/work_photo_record.dart';
import '../constants/app_colors.dart';
import '../providers/app_providers.dart';

/// Generates realistic-looking offline demo content — job photos, attendance
/// history, and a profile — so the app looks populated for QA and Play
/// Store screenshots. Never runs on its own; always an explicit action from
/// Profile → Data & Backup, and fully reversible via [clearSampleData].
class SeedDataService {
  const SeedDataService._();

  static const _uuid = Uuid();
  static const seedPhotoIdsKey = 'seedPhotoIds';
  static const seedAttendanceIdsKey = 'seedAttendanceIds';

  static bool hasSeedData(WidgetRef ref) {
    final box = ref.read(storageServiceProvider).settingsBox;
    final ids = box.get(seedPhotoIdsKey) as List?;
    return ids != null && ids.isNotEmpty;
  }

  // ---------------------------------------------------------------------
  // Sample pools
  // ---------------------------------------------------------------------

  static const _projects = [
    'Renovasi Gudang A',
    'Instalasi Listrik Blok C',
    'Pengecatan Fasad Gedung',
    'Maintenance AC Lantai 2',
    'Pemasangan Pipa Air',
    'Perbaikan Atap Gudang',
    'Pemasangan Panel Surya',
    'Renovasi Toilet Umum',
  ];

  static const _clients = [
    'PT Sinar Abadi Jaya',
    'CV Karya Mandiri',
    'Kantor Pusat BSD',
    'Apartemen Grand View',
    'Pergudangan Cikarang',
    'Ruko Metro Business Park',
  ];

  static const _places = [
    (name: 'Jakarta Selatan', lat: -6.2615, lng: 106.8106),
    (name: 'Bekasi', lat: -6.2383, lng: 107.0021),
    (name: 'Tangerang', lat: -6.1783, lng: 106.6319),
    (name: 'Depok', lat: -6.4025, lng: 106.7942),
    (name: 'Cikarang', lat: -6.2650, lng: 107.1500),
    (name: 'Bogor', lat: -6.5971, lng: 106.8060),
  ];

  static const _tagPool = ['sebelum', 'sesudah', 'progress', 'inspeksi', 'aman'];

  static const _notePool = [
    'Pekerjaan sesuai jadwal, tidak ada kendala.',
    'Material sudah terpasang, menunggu inspeksi QC.',
    'Ditemukan retak kecil, sudah diperbaiki.',
    'Progress 80%, estimasi selesai besok.',
    'Kondisi aman, siap serah terima.',
  ];

  static const _iconPool = [
    Icons.construction,
    Icons.electrical_services,
    Icons.format_paint,
    Icons.ac_unit,
    Icons.plumbing,
    Icons.roofing,
    Icons.solar_power,
    Icons.cleaning_services,
  ];

  static const _gradientPool = <List<Color>>[
    AppColors.nebulaGradient,
    AppColors.brandGradient,
    AppColors.accentGradient,
    [AppColors.info, AppColors.primary],
    [AppColors.accentSoft, AppColors.accent],
    [AppColors.primarySoft, AppColors.primaryDeep],
  ];

  // ---------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------

  static Future<void> loadSampleData(WidgetRef ref) async {
    final rand = Random();
    await _seedProfile(ref);
    await _seedSettings(ref);
    final photoIds = await _seedPhotos(ref, rand);
    final attendanceIds = await _seedAttendance(ref, rand);

    final box = ref.read(storageServiceProvider).settingsBox;
    await box.put(seedPhotoIdsKey, photoIds);
    await box.put(seedAttendanceIdsKey, attendanceIds);

    ref.read(profileControllerProvider.notifier).refresh();
    ref.read(photoControllerProvider.notifier).reload();
    ref.read(attendanceControllerProvider.notifier).reload();
  }

  static Future<void> clearSampleData(WidgetRef ref) async {
    final box = ref.read(storageServiceProvider).settingsBox;
    final photoIds = (box.get(seedPhotoIdsKey) as List?)?.cast<String>() ?? const <String>[];
    final attendanceIds =
        (box.get(seedAttendanceIdsKey) as List?)?.cast<String>() ?? const <String>[];

    final photoRepo = ref.read(workPhotoRepositoryProvider);
    for (final id in photoIds) {
      await photoRepo.delete(id);
    }
    final attendanceRepo = ref.read(attendanceRepositoryProvider);
    for (final id in attendanceIds) {
      await attendanceRepo.deleteRecord(id);
    }

    final dir = await _seedPhotoDir();
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }

    await box.delete(seedPhotoIdsKey);
    await box.delete(seedAttendanceIdsKey);

    ref.read(photoControllerProvider.notifier).reload();
    ref.read(attendanceControllerProvider.notifier).reload();
  }

  // ---------------------------------------------------------------------
  // Seeding steps
  // ---------------------------------------------------------------------

  static Future<void> _seedProfile(WidgetRef ref) async {
    final profile = ref.read(profileControllerProvider);
    if (profile.name.isNotEmpty) return; // never overwrite a real profile
    await ref.read(profileControllerProvider.notifier).save(
          name: 'Dimas Pratama',
          role: 'Teknisi Lapangan',
          hourlyRate: 75000,
        );
  }

  static Future<void> _seedSettings(WidgetRef ref) async {
    final settingsCtrl = ref.read(settingsControllerProvider.notifier);
    await settingsCtrl.setAttendanceEnabled(true);
    final office = _places.first;
    await settingsCtrl.setOffice(
      name: 'Kantor Pusat - ${office.name}',
      lat: office.lat,
      lng: office.lng,
    );
  }

  static Future<Directory> _seedPhotoDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/seed_photos');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  static Future<List<String>> _seedPhotos(WidgetRef ref, Random rand) async {
    final dir = await _seedPhotoDir();
    final repo = ref.read(workPhotoRepositoryProvider);
    final ids = <String>[];
    final now = DateTime.now();

    const count = 16;
    for (var i = 0; i < count; i++) {
      final daysAgo = rand.nextInt(28);
      final hour = 7 + rand.nextInt(10);
      final minute = rand.nextInt(60);
      final capturedLocal = DateTime(now.year, now.month, now.day, hour, minute)
          .subtract(Duration(days: daysAgo));
      final project = _projects[rand.nextInt(_projects.length)];
      final client = _clients[rand.nextInt(_clients.length)];
      final place = _places[rand.nextInt(_places.length)];
      final icon = _iconPool[rand.nextInt(_iconPool.length)];
      final gradient = _gradientPool[rand.nextInt(_gradientPool.length)];
      final tags = (List<String>.from(_tagPool)..shuffle(rand))
          .take(1 + rand.nextInt(2))
          .toList();
      final note = rand.nextBool() ? _notePool[rand.nextInt(_notePool.length)] : null;

      final id = _uuid.v4();
      final bytes = await _renderPlaceholder(gradient: gradient, icon: icon, label: project);
      final file = File('${dir.path}/$id.png');
      await file.writeAsBytes(bytes, flush: true);

      final record = WorkPhotoRecord(
        id: id,
        imagePath: file.path,
        capturedAtUtc: capturedLocal.toUtc(),
        latitude: place.lat + (rand.nextDouble() - 0.5) * 0.01,
        longitude: place.lng + (rand.nextDouble() - 0.5) * 0.01,
        placeName: place.name,
        note: note,
        projectName: project,
        clientName: client,
        tags: tags,
      );
      await repo.save(record);
      ids.add(id);
    }
    return ids;
  }

  static Future<List<String>> _seedAttendance(WidgetRef ref, Random rand) async {
    final repo = ref.read(attendanceRepositoryProvider);
    final ids = <String>[];
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);

    var collected = 0;
    var offset = 0;
    while (collected < 18 && offset < 40) {
      final day = todayStart.subtract(Duration(days: offset));
      offset++;
      if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) {
        continue;
      }

      final place = _places[rand.nextInt(_places.length)];
      final checkIn = day.add(Duration(hours: 7 + rand.nextInt(2), minutes: rand.nextInt(60)));

      final isMostRecentWorkday = collected == 0;
      DateTime? checkOut;
      var breaks = const <AttendanceBreak>[];
      if (!isMostRecentWorkday || rand.nextBool()) {
        checkOut =
            day.add(Duration(hours: 16 + rand.nextInt(3), minutes: rand.nextInt(60)));
        if (rand.nextBool()) {
          final breakStart = day.add(const Duration(hours: 12));
          breaks = [
            AttendanceBreak(
              startUtc: breakStart.toUtc(),
              endUtc: breakStart.add(Duration(minutes: 30 + rand.nextInt(30))).toUtc(),
            ),
          ];
        }
      }

      final id = _uuid.v4();
      final record = AttendanceRecord(
        id: id,
        checkInUtc: checkIn.toUtc(),
        checkInLatitude: place.lat,
        checkInLongitude: place.lng,
        checkInLocation: place.name,
        checkOutUtc: checkOut?.toUtc(),
        checkOutLatitude: checkOut != null ? place.lat : null,
        checkOutLongitude: checkOut != null ? place.lng : null,
        checkOutLocation: checkOut != null ? place.name : null,
        breaks: breaks,
        manual: rand.nextDouble() < 0.15,
      );
      await repo.saveRecord(record);
      ids.add(id);
      collected++;
    }
    return ids;
  }

  // ---------------------------------------------------------------------
  // Placeholder image rendering (no bundled photo assets needed)
  // ---------------------------------------------------------------------

  static Future<Uint8List> _renderPlaceholder({
    required List<Color> gradient,
    required IconData icon,
    required String label,
  }) async {
    const size = Size(900, 1200);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, size.width, size.height));

    final stops = gradient.length == 1
        ? null
        : [for (var i = 0; i < gradient.length; i++) i / (gradient.length - 1)];
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(size.width, size.height),
        gradient,
        stops,
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final circlePaint = Paint()..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.15), 220, circlePaint);
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.92), 260, circlePaint);

    final iconPainter = TextPainter(textDirection: TextDirection.ltr)
      ..text = TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 220,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white.withValues(alpha: 0.92),
        ),
      )
      ..layout();
    iconPainter.paint(
      canvas,
      Offset((size.width - iconPainter.width) / 2, size.height * 0.32),
    );

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )
      ..text = TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 58,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          fontFamily: 'PlusJakartaSans',
        ),
      )
      ..layout(maxWidth: size.width - 100);
    textPainter.paint(
      canvas,
      Offset((size.width - textPainter.width) / 2, size.height - 260),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.toInt(), size.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
}
