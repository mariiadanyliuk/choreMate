// ignore_for_file: prefer_initializing_formals

import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../core/config/app_config.dart';

/// Thrown with a ready-to-show message when an upload fails.
class StorageException implements Exception {
  const StorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Repository for Firebase Cloud Storage
/// (bucket `choremate-app-md.firebasestorage.app`).
///
/// Files are never written to the bucket root: every user gets their own
/// `users/{uid}/…` folder, which the Storage Security Rules rely on.
class StorageRepository {
  StorageRepository({FirebaseStorage? storage}) : _storage = storage;

  /// Matches the 5 MB limit in `storage.rules`.
  static const int maxBytes = 5 * 1024 * 1024;

  FirebaseStorage? _storage;

  FirebaseStorage get _instance => _storage ??= FirebaseStorage.instance;

  /// Uploads a profile photo and returns its public download URL.
  Future<String> uploadAvatar({
    required String uid,
    required Uint8List bytes,
    required String fileName,
    String? contentType,
  }) async {
    if (bytes.isEmpty) {
      throw const StorageException('Файл порожній.');
    }
    if (bytes.length > maxBytes) {
      throw const StorageException('Фото має бути не більше 5 МБ.');
    }
    final String type = contentType ?? _contentTypeFor(fileName);
    if (!type.startsWith('image/')) {
      throw const StorageException('Оберіть зображення (JPG, PNG, WEBP).');
    }

    final String extension = _extensionFor(type);
    final Reference ref = _instance.ref(
      'users/$uid/avatar/${DateTime.now().millisecondsSinceEpoch}.$extension',
    );
    try {
      appLog('Storage: uploading ${bytes.length} bytes to ${ref.fullPath}');
      await ref.putData(bytes, SettableMetadata(contentType: type));
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException(_messageFor(e));
    }
  }

  /// Removes a previously uploaded file. Foreign URLs (e.g. preset Unsplash
  /// avatars) are ignored.
  Future<void> deleteByUrl(String url) async {
    if (!url.contains('firebasestorage.googleapis.com')) return;
    try {
      await _instance.refFromURL(url).delete();
    } on FirebaseException {
      // Already deleted or no access — nothing else to clean up.
    }
  }

  static String _contentTypeFor(String fileName) {
    final String name = fileName.toLowerCase();
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.webp')) return 'image/webp';
    if (name.endsWith('.gif')) return 'image/gif';
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
    return 'application/octet-stream';
  }

  static String _extensionFor(String contentType) {
    switch (contentType) {
      case 'image/png':
        return 'png';
      case 'image/webp':
        return 'webp';
      case 'image/gif':
        return 'gif';
      default:
        return 'jpg';
    }
  }

  static String _messageFor(FirebaseException e) {
    switch (e.code) {
      case 'unauthorized':
      case 'unauthenticated':
        return 'Немає доступу до сховища. Увійдіть ще раз.';
      case 'quota-exceeded':
        return 'Перевищено ліміт сховища.';
      case 'retry-limit-exceeded':
        return 'Немає з’єднання. Спробуйте ще раз.';
      default:
        return 'Не вдалося завантажити фото. Спробуйте ще раз.';
    }
  }
}
