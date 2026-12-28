import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_tool_shed/utils/logger.dart';
import 'package:path/path.dart' as p;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  static String _resolveExtension(XFile file) {
    final fromName = p.extension(file.name).toLowerCase();
    if (fromName.isNotEmpty) return fromName;

    final fromPath = p.extension(file.path).toLowerCase();
    if (fromPath.isNotEmpty && !fromPath.contains(':')) return fromPath;

    final mime = file.mimeType?.toLowerCase() ?? '';
    if (mime.contains('png')) return '.png';
    if (mime.contains('webp')) return '.webp';
    if (mime.contains('gif')) return '.gif';
    return '.jpg';
  }

  static String _resolveContentType(XFile file, String extension) {
    final mime = file.mimeType?.toLowerCase();
    if (mime != null && mime.startsWith('image/')) {
      return mime == 'image/jpg' ? 'image/jpeg' : mime;
    }
    switch (extension.toLowerCase()) {
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      case '.gif':
        return 'image/gif';
      case '.jpg':
      case '.jpeg':
      default:
        return 'image/jpeg';
    }
  }

  /// Cross-platform image upload (works on Android, iOS, Web, and Windows without dart:io).
  Future<String?> uploadToolImage(
      XFile imageFile, String toolIdOrFileName) async {
    final user = currentUser;
    if (user == null) {
      AppLogger.error('User not logged in. Cannot upload image.');
      throw Exception('User not logged in. Cannot upload image.');
    }

    try {
      final Uint8List bytes = await imageFile.readAsBytes();
      return await uploadToolImageBytes(
        bytes: bytes,
        toolIdOrFileName: toolIdOrFileName,
        extension: _resolveExtension(imageFile),
        contentType: _resolveContentType(imageFile, _resolveExtension(imageFile)),
      );
    } on FirebaseException catch (e, stackTrace) {
      AppLogger.error(
          'Failed to upload image to Firebase Storage (${e.code})', e, stackTrace);
      throw Exception('Failed to upload image: ${e.message}');
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error while uploading image', e, stackTrace);
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<String?> uploadToolImageBytes({
    required Uint8List bytes,
    required String toolIdOrFileName,
    String extension = '.jpg',
    String contentType = 'image/jpeg',
  }) async {
    final user = currentUser;
    if (user == null) {
      throw Exception('User not logged in. Cannot upload image.');
    }

    final normalizedExt = extension.startsWith('.') ? extension : '.$extension';
    final normalizedType =
        contentType == 'image/jpg' ? 'image/jpeg' : contentType;
    final storagePath =
        'users/${user.uid}/tool_images/$toolIdOrFileName$normalizedExt';

    final Reference storageRef = _storage.ref(storagePath);
    final metadata = SettableMetadata(
      contentType: normalizedType,
      customMetadata: {
        'userId': user.uid,
        'uploadedAt': DateTime.now().toIso8601String(),
      },
    );

    final TaskSnapshot snapshot = await storageRef.putData(bytes, metadata);
    final String downloadUrl = await snapshot.ref.getDownloadURL();
    AppLogger.info('Image uploaded successfully to $storagePath');
    return downloadUrl;
  }

  /// Deletes an image from Firebase Storage if [imageUrl] is a valid Firebase Storage URL.
  Future<void> deleteToolImage(String? imageUrl) async {
    if (currentUser == null || imageUrl == null || imageUrl.isEmpty) {
      return;
    }
    if (!imageUrl.startsWith('http://') &&
        !imageUrl.startsWith('https://') &&
        !imageUrl.startsWith('gs://')) {
      return;
    }
    try {
      final Reference storageRef = _storage.refFromURL(imageUrl);
      await storageRef.delete();
    } on FirebaseException catch (e) {
      AppLogger.warning('Could not delete old image from Storage: ${e.code}');
    } catch (e) {
      AppLogger.warning('Unexpected error deleting image from Storage: $e');
    }
  }
}
