import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase.dart';

/// ضغط الصورة في Isolate/خلفية (يعمل على الويب والأندرويد وiOS)
Uint8List _compressBytesSync(Uint8List input) {
  try {
    final decoded = img.decodeImage(input);
    if (decoded == null) return input;
    const maxDim = 960;
    img.Image resized = decoded;
    if (decoded.width > maxDim || decoded.height > maxDim) {
      if (decoded.width >= decoded.height) {
        resized = img.copyResize(decoded, width: maxDim);
      } else {
        resized = img.copyResize(decoded, height: maxDim);
      }
    }
    final compressed = Uint8List.fromList(img.encodeJpg(resized, quality: 72));
    return compressed.lengthInBytes < input.lengthInBytes ? compressed : input;
  } catch (_) {
    return input;
  }
}

/// خدمة موحدة وسريعة لرفع وضغط الصور إلى Supabase Storage:
/// - تضغط الصور فعلياً على الويب والأندرويد وiOS (أقصى عرض 960px وبجودة JPEG 72%)
/// - تضيف contentType الصحيح وتحدد مهلة زمنية لتفادي التعليق
/// - تدعم التحول التلقائي لحاوية احتياطية (`avatars`) إن لم تكن الحاوية الأساسية جاهزة
class ImageUploadService {
  static const int maxDimension = 960;
  static const int jpegQuality = 72;
  static const int maxBytesAllowed = 8 * 1024 * 1024; // 8 MB before compression
  static const Duration uploadTimeout = Duration(seconds: 25);

  /// اختيار صورة من المعرض
  static Future<XFile?> pickCompressedImage({
    ImageSource source = ImageSource.gallery,
  }) async {
    return ImagePicker().pickImage(
      source: source,
      imageQuality: jpegQuality,
      maxWidth: maxDimension.toDouble(),
      maxHeight: maxDimension.toDouble(),
    );
  }

  /// ضغط بايتات الصورة تلقائياً (خصوصاً على الويب حيث يتجاهل image_picker معاملات الضغط)
  static Future<Uint8List> compressIfNeeded(Uint8List bytes) async {
    if (bytes.lengthInBytes <= 180 * 1024) return bytes;
    if (kIsWeb) {
      return _compressBytesSync(bytes);
    }
    return compute(_compressBytesSync, bytes);
  }

  /// رفع بايتات صورة إلى Supabase Storage مع ضغط تلقائي و fallback لحاوية `avatars`
  static Future<String> uploadBytes({
    required Uint8List bytes,
    required String path,
    String bucket = 'avatars',
    String fallbackBucket = 'avatars',
    String contentType = 'image/jpeg',
    bool alreadyCompressed = false,
  }) async {
    if (bytes.lengthInBytes > maxBytesAllowed) {
      throw Exception('حجم الصورة كبير جداً (الحد الأقصى 8 ميجابايت)');
    }

    final optimized = alreadyCompressed ? bytes : await compressIfNeeded(bytes);

    Future<String> tryBucket(String targetBucket) async {
      await supabase.storage
          .from(targetBucket)
          .uploadBinary(
            path,
            optimized,
            fileOptions: FileOptions(
              upsert: true,
              contentType: contentType,
              cacheControl: '3600',
            ),
          )
          .timeout(uploadTimeout);
      return supabase.storage.from(targetBucket).getPublicUrl(path);
    }

    try {
      return await tryBucket(bucket);
    } catch (e) {
      if (bucket != fallbackBucket) {
        return await tryBucket(fallbackBucket);
      }
      rethrow;
    }
  }

  /// اختيار صورة وضغطها ورفعها مباشرة مع إشعار بالحجم بعد الضغط
  static Future<String?> pickAndUpload(
    BuildContext context, {
    required String prefix,
    String bucket = 'avatars',
  }) async {
    try {
      final picked = await pickCompressedImage();
      if (picked == null) return null;
      final rawBytes = await picked.readAsBytes();
      final optimized = await compressIfNeeded(rawBytes);
      final path = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url = await uploadBytes(
        bytes: optimized,
        path: path,
        bucket: bucket,
        fallbackBucket: 'avatars',
        alreadyCompressed: true,
      );
      if (context.mounted) {
        final kb = (optimized.lengthInBytes / 1024).round();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم ضغط الصورة ورفعها بنجاح ($kb KB)')),
        );
      }
      return url;
    } on TimeoutException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('انتهت مهلة رفع الصورة — تأكد من سرعة الإنترنت وحاول مجدداً'),
          ),
        );
      }
      return null;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر رفع الصورة: $e')),
        );
      }
      return null;
    }
  }
}
