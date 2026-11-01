import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constants/app_colors.dart';
import 'session_service.dart';

class PermissionService {
  /// Prompt and request all first-time runtime permissions:
  /// Location (nearby mess/food), Notifications, and File Storage/Photos.
  static Future<void> requestFirstTimePermissions(BuildContext context) async {
    final bool alreadyRequested = await SessionService.havePermissionsBeenRequested();
    if (alreadyRequested) return;

    if (!context.mounted) return;

    // Show a clean rationale modal before native OS permission popups
    final bool proceed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Row(
                children: [
                  Icon(Icons.shield_outlined, color: AppColors.primary, size: 28),
                  SizedBox(width: 10),
                  Text(
                    'App Permissions',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'To provide the best campus experience, ReviewBox needs access to:',
                    style: TextStyle(fontSize: 13, height: 1.4),
                  ),
                  SizedBox(height: 14),
                  _PermissionItem(
                    icon: Icons.location_on_rounded,
                    title: 'Location Access',
                    desc: 'Find messes, food courts, and gadget shops near your campus.',
                  ),
                  SizedBox(height: 10),
                  _PermissionItem(
                    icon: Icons.notifications_active_rounded,
                    title: 'Notifications',
                    desc: 'Get real-time upvotes, comments, and review updates.',
                  ),
                  SizedBox(height: 10),
                  _PermissionItem(
                    icon: Icons.folder_special_rounded,
                    title: 'File Manager & Photos',
                    desc: 'Upload photos/videos of messes, dishes, and gadget reviews.',
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Skip for Now'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(110, 44),
                  ),
                  child: const Text('Allow Access'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (proceed) {
      // Request Location Permission
      await Permission.location.request();

      // Request Notification Permission
      await Permission.notification.request();

      // Request Storage / Photos Permission
      if (await Permission.photos.isDenied) {
        await Permission.photos.request();
      }
      if (await Permission.storage.isDenied) {
        await Permission.storage.request();
      }
    }

    await SessionService.setPermissionsRequested();
  }
}

class _PermissionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _PermissionItem({
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                desc,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
