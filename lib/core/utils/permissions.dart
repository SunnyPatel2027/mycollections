import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class PermissionHelper {
  static Future<bool> camera(BuildContext context) => _ask(
    context,
    Permission.camera,
    'Camera access is required to take photos.',
  );

  static Future<bool> photos(BuildContext context) async {
    if (Platform.isIOS) {
      return _ask(
        context,
        Permission.photos,
        'Photo access is required to pick images.',
      );
    } else {
      return _ask(
        context,
        Permission.storage,
        'Storage access is required to pick images.',
      );
    }
  }

  static Future<bool> _ask(
    BuildContext context,
    Permission permission,
    String message,
  ) async {
    var status = await permission.status;

    if (status.isGranted) return true;

    status = await permission.request();

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      final open = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Permission required'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context, true);
                await openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
      return open ?? false;
    }

    return false;
  }
}
