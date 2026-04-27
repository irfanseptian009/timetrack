import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/date_time_utils.dart';
import '../data/models/work_photo_record.dart';

class WorkPhotoWatermark extends StatelessWidget {
  const WorkPhotoWatermark({
    super.key,
    required this.record,
    required this.style,
  });

  final WorkPhotoRecord record;
  final String style;

  @override
  Widget build(BuildContext context) {
    final lines = [
      DateTimeUtils.formatDateTime(record.capturedAtUtc.toLocal()),
      record.placeName,
      if (record.projectName != null) 'Project: ${record.projectName}',
      if (record.clientName != null) 'Client: ${record.clientName}',
    ];

    final compact = style == 'compact';

    return Container(
      margin: const EdgeInsets.all(8),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_rounded, size: 12, color: Colors.white),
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
    );
  }
}
