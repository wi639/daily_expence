import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> captureReceipt() async {
    try {
      // Request camera permission
      final PermissionStatus cameraStatus = await Permission.camera.request();
      if (!cameraStatus.isGranted) {
        return null;
      }

      // Capture image from camera
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1200,
        maxHeight: 1600,
        imageQuality: 80,
      );

      if (image == null) return null;

      // Save to app directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File savedImage = File('${appDir.path}/$fileName');

      // Copy the image to app directory
      await File(image.path).copy(savedImage.path);

      return savedImage.path;
    } catch (e) {
      print('Error capturing receipt: $e');
      return null;
    }
  }

  static Future<String?> pickReceiptFromGallery() async {
    try {
      // Request gallery permission
      final PermissionStatus galleryStatus = await _getGalleryPermission();
      if (!galleryStatus.isGranted) {
        return null;
      }

      // Pick image from gallery
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1600,
        imageQuality: 80,
      );

      if (image == null) return null;

      // Save to app directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File savedImage = File('${appDir.path}/$fileName');

      await File(image.path).copy(savedImage.path);

      return savedImage.path;
    } catch (e) {
      print('Error picking receipt from gallery: $e');
      return null;
    }
  }

  static Future<bool> deleteReceiptImage(String? imagePath) async {
    try {
      if (imagePath == null || imagePath.isEmpty) return true;

      final File file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
      return true;
    } catch (e) {
      print('Error deleting receipt image: $e');
      return false;
    }
  }

  static Future<bool> hasCameraPermission() async {
    try {
      final PermissionStatus status = await Permission.camera.status;
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> hasGalleryPermission() async {
    try {
      final PermissionStatus status = await _getGalleryPermissionStatus();
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }

  // Platform-specific gallery permission handling
  static Future<PermissionStatus> _getGalleryPermission() async {
    if (Platform.isAndroid) {
      return await Permission.storage.request();
    } else if (Platform.isIOS) {
      return await Permission.photos.request();
    }
    return PermissionStatus.denied;
  }

  static Future<PermissionStatus> _getGalleryPermissionStatus() async {
    if (Platform.isAndroid) {
      return await Permission.storage.status;
    } else if (Platform.isIOS) {
      return await Permission.photos.status;
    }
    return PermissionStatus.denied;
  }

  // Simplified camera availability check
  static Future<bool> _isCameraAvailable() async {
    try {
      // For most devices, we assume camera is available
      // In a production app, you might want more sophisticated checks
      return true;
    } catch (e) {
      return false;
    }
  }
}