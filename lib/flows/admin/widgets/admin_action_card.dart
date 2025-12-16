// // lib/flows/admin/widgets/admin_action_card.dart
//
// import 'package:flutter/material.dart';
// import 'package:scholar_path/core/app_theme.dart';
//
// class AdminActionCard extends StatelessWidget {
//   final String title;
//   final String? subtitle; // <-- This is what was missing
//   final IconData icon;
//   final VoidCallback onTap;
//
//   const AdminActionCard({
//     super.key,
//     required this.title,
//     this.subtitle, // <-- Added here
//     required this.icon,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radius)),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(AppConstants.radius),
//         onTap: onTap,
//         child: Padding(
//           padding: const EdgeInsets.all(AppConstants.mediumSpacing),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(icon, size: 32, color: theme.colorScheme.primary),
//               const SizedBox(height: 12),
//               Text(
//                 title,
//                 textAlign: TextAlign.center,
//                 style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//               ),
//               if (subtitle != null) ...[
//                 const SizedBox(height: 4),
//                 Text(
//                   subtitle!,
//                   textAlign: TextAlign.center,
//                   style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }