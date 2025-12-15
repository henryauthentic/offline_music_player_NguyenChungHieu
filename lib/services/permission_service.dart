// lib/services/permission_service.dart
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class PermissionService {
  // Check Android version
  Future<int> getAndroidVersion() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      return androidInfo.version.sdkInt;
    }
    return 0;
  }

  // Request appropriate permissions based on Android version
  Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidVersion = await getAndroidVersion();
      
      // Android 13+ (API 33+) requires READ_MEDIA_AUDIO
      if (androidVersion >= 33) {
        return await requestAudioPermission();
      } else {
        // Android 12 and below use READ_EXTERNAL_STORAGE
        return await _requestLegacyStoragePermission();
      }
    } else if (Platform.isIOS) {
      // iOS uses media library permission
      return await Permission.mediaLibrary.request().isGranted;
    }
    
    return false;
  }

  // Request legacy storage permission (Android < 13)
  Future<bool> _requestLegacyStoragePermission() async {
    var status = await Permission.storage.status;
    
    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      status = await Permission.storage.request();
      return status.isGranted;
    }

    if (status.isPermanentlyDenied) {
      return false;
    }

    return false;
  }

  // Request audio permission (Android 13+)
  Future<bool> requestAudioPermission() async {
    var status = await Permission.audio.status;
    
    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      status = await Permission.audio.request();
      return status.isGranted;
    }

    if (status.isPermanentlyDenied) {
      return false;
    }

    return false;
  }

  // Check if permissions are granted
  Future<bool> hasPermissions() async {
    if (Platform.isAndroid) {
      final androidVersion = await getAndroidVersion();
      
      if (androidVersion >= 33) {
        return await Permission.audio.isGranted;
      } else {
        return await Permission.storage.isGranted;
      }
    } else if (Platform.isIOS) {
      return await Permission.mediaLibrary.isGranted;
    }
    
    return false;
  }

  // Check if permission is permanently denied
  Future<bool> isPermanentlyDenied() async {
    if (Platform.isAndroid) {
      final androidVersion = await getAndroidVersion();
      
      if (androidVersion >= 33) {
        return await Permission.audio.isPermanentlyDenied;
      } else {
        return await Permission.storage.isPermanentlyDenied;
      }
    } else if (Platform.isIOS) {
      return await Permission.mediaLibrary.isPermanentlyDenied;
    }
    
    return false;
  }
}