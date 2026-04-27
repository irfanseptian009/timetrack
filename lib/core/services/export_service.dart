import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../data/models/attendance_record.dart';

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
}
