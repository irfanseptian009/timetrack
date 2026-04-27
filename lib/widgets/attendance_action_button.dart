import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class AttendanceActionButton extends StatelessWidget {
  const AttendanceActionButton({
    super.key,
    required this.isWorking,
    required this.busy,
    required this.onPressed,
  });

  final bool isWorking;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: busy ? null : onPressed,
      backgroundColor: isWorking ? Colors.black87 : AppColors.primary,
      foregroundColor: Colors.white,
      icon: busy
          ? const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Icon(isWorking ? Icons.logout_rounded : Icons.login_rounded),
      label: Text(isWorking ? 'Check Out' : 'Check In'),
    );
  }
}
