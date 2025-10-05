import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/material_service.dart';
import 'package:scholar_path/widgets/common_drawer.dart';

@RoutePage()
class StudentMaterialListScreen extends StatelessWidget {
  const StudentMaterialListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Study Materials"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const CommonDrawer(userRole: UserRole.student),
      body: StreamBuilder<QuerySnapshot>(
        stream: MaterialService().getMaterialsByStudentStream(AuthService().currentUser!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.menu_book,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppConstants.mediumSpacing),
                  Text(
                    'No materials available',
                    style: AppFonts.titleLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallSpacing),
                  Text(
                    'Your teachers haven\'t shared any materials yet',
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          
          final materials = snapshot.data!.docs
              .map((doc) => MaterialModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
              .toList();
          
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            itemCount: materials.length,
            itemBuilder: (context, index) {
              final material = materials[index];
              return Card(
                elevation: AppConstants.cardElevation,
                margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(AppConstants.itemSpacing),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.2),
                    child: Icon(
                      _getMaterialIcon(material.fileUrl),
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    material.title,
                    style: AppFonts.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppConstants.smallSpacing),
                      Text(
                        material.description,
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppConstants.smallSpacing),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppConstants.smallSpacing),
                          Text(
                            "Uploaded: ${_formatDate(material.createdAt)}",
                            style: AppFonts.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    context.router.push(
                      MaterialViewerRoute(file: material),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _getMaterialIcon(String? fileUrl) {
    if (fileUrl == null || fileUrl.isEmpty) {
      return Icons.menu_book;
    }
    
    final extension = fileUrl.toLowerCase().split('.').last;
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'mp4':
      case 'avi':
      case 'mov':
        return Icons.video_library;
      case 'mp3':
      case 'wav':
        return Icons.audiotrack;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return Icons.image;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      default:
        return Icons.link;
    }
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  

  Future<void> _logout(BuildContext context) async {
    await AuthService().signOut();
    context.router.replaceAll([const StudentLoginRoute()]);
  }
}


