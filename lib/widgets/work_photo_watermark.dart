import 'dart:io';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/date_time_utils.dart';
import '../data/models/work_photo_record.dart';

/// Frosted, branded watermark stamped onto job-photo previews and exports.
class WorkPhotoWatermark extends StatelessWidget {
  const WorkPhotoWatermark({
    super.key,
    required this.record,
    required this.style,
    this.logoPath,
    this.opacity = 0.6,
    this.scale = 1.0,
  });

  final WorkPhotoRecord record;
  final String style;
  final String? logoPath;
  final double opacity;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final lines = [
      DateTimeUtils.formatDateTime(record.capturedAtUtc.toLocal()),
      record.placeName,
      if (record.projectName != null) 'Project: ${record.projectName}',
      if (record.clientName != null) 'Client: ${record.clientName}',
    ];

    final compact = style == 'compact';

    return Transform.scale(
      scale: scale,
      alignment: Alignment.bottomLeft,
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 5 : 7,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: opacity),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (logoPath != null && logoPath!.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(right: 4),
                    height: compact ? 14 : 18,
                    width: compact ? 14 : 18,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Image.file(
                      File(logoPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  )
                else
                  const Icon(Icons.verified_rounded,
                      size: 12, color: AppColors.accent),
                const SizedBox(width: 4),
                Text(
                  'TimeTrack Proof',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 9 : 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            for (final line in lines.take(compact ? 2 : lines.length))
              Text(
                line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 8.5 : 9,
                  height: 1.2,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
