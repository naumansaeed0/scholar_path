import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';

class UserApprovalCard extends StatelessWidget {
  final Map<String, dynamic> userData;
  final VoidCallback onApprove;
  final VoidCallback onDecline;

  const UserApprovalCard({
    super.key,
    required this.userData,
    required this.onApprove,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 25,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person_rounded, size: 30, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userData['name'] ?? 'Unnamed User',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userData['email'] ?? 'No email',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check_circle_rounded, color: Colors.green),
                  onPressed: onApprove,
                  tooltip: 'Approve User',
                ),
                IconButton(
                  icon: const Icon(Icons.cancel_rounded, color: AppColors.error),
                  onPressed: onDecline,
                  tooltip: 'Decline User',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}