import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';

class LibraryMaterialCard extends StatelessWidget {
  final Map<String, dynamic> materialData;
  final VoidCallback? onApprove;
  final VoidCallback? onDelete;

  const LibraryMaterialCard({
    super.key,
    required this.materialData,
    this.onApprove,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final rating = (materialData['rating'] ?? 0).toDouble();
    final title = materialData['title'] ?? "Untitled Material";

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(Icons.library_books_rounded, color: AppColors.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.primary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              materialData['description'] ?? "No description",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text(
                  rating.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onApprove != null)
              IconButton(
                icon: const Icon(Icons.check_circle, color: Colors.green),
                onPressed: onApprove,
                tooltip: "Approve & Add to Library",
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: onDelete,
                tooltip: "Delete Material",
              ),
          ],
        ),
      ),
    );
  }
}
