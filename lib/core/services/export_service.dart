import 'dart:io';

import 'package:archive/archive.dart';
import 'package:archive/archive_io.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../data/models/attendance_record.dart';
import '../../data/models/work_photo_record.dart';

class ExportService {
  Future<String> exportCsv({
    required List<AttendanceRecord> records,
    required DateTime nowUtc,
  }) async {
    final rows = <List<dynamic>>[
      [
        'ID',
        'Check In (UTC)',
        'Check Out (UTC)',
        'Duration Minutes',
        'Check In Location',
        'Check Out Location',
        'Check In Lat',
        'Check In Lng',
        'Check Out Lat',
        'Check Out Lng',
        'Synced',
      ],
      ...records.map((record) {
        return [
          record.id,
          record.checkInUtc.toIso8601String(),
          record.checkOutUtc?.toIso8601String() ?? '-',
          record.durationAt(nowUtc).inMinutes,
          record.checkInLocation,
          record.checkOutLocation ?? '-',
          record.checkInLatitude,
          record.checkInLongitude,
          record.checkOutLatitude ?? '-',
          record.checkOutLongitude ?? '-',
          record.synced,
        ];
      }),
    ];

    final csvText = const ListToCsvConverter().convert(rows);
    final directory = await getTemporaryDirectory();
    final filename = 'timetrack_report_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${directory.path}/$filename');
    await file.writeAsString(csvText);
    return file.path;
  }

  Future<String> exportPdf({
    required List<AttendanceRecord> records,
    required DateTime nowUtc,
  }) async {
    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return [
            pw.Text(
              'TimeTrack Pro Attendance Report',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text('Generated at: ${DateTime.now().toIso8601String()}'),
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              headers: const ['Date', 'In', 'Out', 'Duration', 'Location'],
              data: records.map((record) {
                final inLocal = record.checkInUtc.toLocal();
                final outLocal = record.checkOutUtc?.toLocal();
                final duration = record.durationAt(nowUtc);
                return [
                  '${inLocal.year}-${inLocal.month.toString().padLeft(2, '0')}-${inLocal.day.toString().padLeft(2, '0')}',
                  '${inLocal.hour.toString().padLeft(2, '0')}:${inLocal.minute.toString().padLeft(2, '0')}',
                  outLocal == null
                      ? '-'
                      : '${outLocal.hour.toString().padLeft(2, '0')}:${outLocal.minute.toString().padLeft(2, '0')}',
                  '${duration.inHours.toString().padLeft(2, '0')}:${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}',
                  record.checkInLocation,
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    final bytes = await document.save();
    final directory = await getTemporaryDirectory();
    final filename = 'timetrack_report_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('${directory.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<void> shareFile(String filePath) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(filePath)]),
    );
  }

  Future<String> exportPhotoPdf({
    required List<WorkPhotoRecord> records,
  }) async {
    final document = pw.Document();

    for (final record in records) {
      final file = File(record.imagePath);
      if (!file.existsSync()) continue;
      final bytes = await file.readAsBytes();
      final image = pw.MemoryImage(bytes);

      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  record.projectName ?? 'Tanpa proyek',
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
                if (record.clientName != null)
                  pw.Text('Klien: ${record.clientName}'),
                pw.SizedBox(height: 6),
                pw.Text('Waktu: ${record.capturedAtUtc.toLocal()}'),
                pw.Text('Lokasi: ${record.placeName}'),
                pw.Text('Koordinat: ${record.latitude}, ${record.longitude}'),
                if (record.note != null) ...[
                  pw.SizedBox(height: 6),
                  pw.Text('Catatan: ${record.note}'),
                ],
                pw.SizedBox(height: 12),
                pw.Expanded(child: pw.Image(image, fit: pw.BoxFit.contain)),
              ],
            );
          },
        ),
      );
    }

    final output = await document.save();
    final directory = await getTemporaryDirectory();
    final filename = 'timetrack_jobphoto_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final pdfFile = File('${directory.path}/$filename');
    await pdfFile.writeAsBytes(output, flush: true);
    return pdfFile.path;
  }

  Future<String> exportPhotoZip({
    required List<WorkPhotoRecord> records,
  }) async {
    final archive = Archive();
    for (final record in records) {
      final file = File(record.imagePath);
      if (!file.existsSync()) continue;
      final bytes = await file.readAsBytes();
      final filename = record.imagePath.split('/').last;
      archive.addFile(ArchiveFile(filename, bytes.length, bytes));
    }

    final zipData = ZipEncoder().encode(archive);

    final directory = await getTemporaryDirectory();
    final filename = 'timetrack_jobphoto_${DateTime.now().millisecondsSinceEpoch}.zip';
    final zipFile = File('${directory.path}/$filename');
    await zipFile.writeAsBytes(zipData, flush: true);
    return zipFile.path;
  }

  Future<String> exportProjectReportPdf({
    required String projectName,
    required List<WorkPhotoRecord> records,
  }) async {
    final document = pw.Document();

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'TimeTrack Pro - Project Report',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              pw.Text('Project: $projectName'),
              pw.Text('Total photos: ${records.length}'),
              pw.Text('Generated: ${DateTime.now().toIso8601String()}'),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.Text(
                'Summary',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'Locations: ${records.map((e) => e.placeName).toSet().length}',
              ),
              pw.Text(
                'Clients: ${records.map((e) => e.clientName).whereType<String>().toSet().length}',
              ),
            ],
          );
        },
      ),
    );

    for (final record in records) {
      final file = File(record.imagePath);
      if (!file.existsSync()) continue;
      final bytes = await file.readAsBytes();
      final image = pw.MemoryImage(bytes);

      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  record.projectName ?? 'Tanpa proyek',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
                if (record.clientName != null)
                  pw.Text('Client: ${record.clientName}'),
                pw.Text('Time: ${record.capturedAtUtc.toLocal()}'),
                pw.Text('Location: ${record.placeName}'),
                if (record.note != null) pw.Text('Note: ${record.note}'),
                pw.SizedBox(height: 10),
                pw.Expanded(child: pw.Image(image, fit: pw.BoxFit.contain)),
              ],
            );
          },
        ),
      );
    }

    final output = await document.save();
    final directory = await getTemporaryDirectory();
    final filename =
        'timetrack_project_${projectName.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final pdfFile = File('${directory.path}/$filename');
    await pdfFile.writeAsBytes(output, flush: true);
    return pdfFile.path;
  }
}
