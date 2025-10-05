import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class TeacherNotificationsScreen extends StatefulWidget {
  const TeacherNotificationsScreen({super.key});

  @override
  State<TeacherNotificationsScreen> createState() => _TeacherNotificationsScreenState();
}

class _TeacherNotificationsScreenState extends State<TeacherNotificationsScreen> {
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'icon': Icons.person_add,
      'title': 'New Student Registration',
      'subtitle': 'John Doe registered in Math 101 class',
      'time': '2 hours ago',
      'color': Colors.green,
      'isRead': false,
    },
    {
      'id': '2',
      'icon': Icons.quiz,
      'title': 'Quiz Completed',
      'subtitle': '5 students completed the Algebra quiz',
      'time': '4 hours ago',
      'color': Colors.blue,
      'isRead': false,
    },
    {
      'id': '3',
      'icon': Icons.assignment_turned_in,
      'title': 'Assignment Submitted',
      'subtitle': 'Sarah Wilson submitted her homework',
      'time': '6 hours ago',
      'color': Colors.orange,
      'isRead': true,
    },
    {
      'id': '4',
      'icon': Icons.school,
      'title': 'Class Schedule Update',
      'subtitle': 'Math 101 class moved to Room 205',
      'time': '1 day ago',
      'color': Colors.purple,
      'isRead': true,
    },
    {
      'id': '5',
      'icon': Icons.star,
      'title': 'Student Achievement',
      'subtitle': 'Mike Johnson scored highest in Physics quiz',
      'time': '2 days ago',
      'color': Colors.amber,
      'isRead': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications", style: AppFonts.titleLarge),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: const Text(
              'Mark All Read',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      drawer: const CommonDrawer(userRole: UserRole.teacher),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Text(
                    'No notifications',
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Text(
                    'You\'re all caught up!',
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return _buildNotificationCard(notification);
              },
            ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final isRead = notification['isRead'] as bool;
    
    return Card(
      elevation: AppConstants.cardElevation,
      margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          color: isRead ? null : AppColors.primary.withOpacity(0.05),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(AppConstants.screenPadding),
          leading: Container(
            padding: const EdgeInsets.all(AppConstants.smallSpacing),
            decoration: BoxDecoration(
              color: (notification['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
            ),
            child: Icon(
              notification['icon'] as IconData,
              color: notification['color'] as Color,
              size: 24,
            ),
          ),
          title: Text(
            notification['title'] as String,
            style: AppFonts.bodyLarge.copyWith(
              fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                notification['subtitle'] as String,
                style: AppFonts.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppConstants.smallSpacing),
              Text(
                notification['time'] as String,
                style: AppFonts.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          trailing: isRead
              ? null
              : Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
          onTap: () => _markAsRead(notification['id'] as String),
        ),
      ),
    );
  }

  void _markAsRead(String notificationId) {
    setState(() {
      final index = _notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        _notifications[index]['isRead'] = true;
      }
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification['isRead'] = true;
      }
    });
  }

  

  Future<void> _logout(BuildContext context) async {
    // TODO: Implement logout
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Logout functionality to be implemented")),
    );
  }
}
