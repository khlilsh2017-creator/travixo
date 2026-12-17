import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase.dart';

/// خدمة موحدة وسريعة لرفع الصور إلى Supabase Storage:
/// - تضغط الصورة تلقائياً قبل الرفع لتقليل الحجم والوقت (max 960px, quality 70%)
/// - تضيف contentType الصحيح وتحدد مهلة زمنية لتفادي التعليق
/// - تدعم التحول التلقائي لحاوية احتياطية (`avatars`) إن لم تكن الحاوية الأساسية جاهزة
class ImageUploadService {
  static const int maxDimension = 960;
  static const int jpegQuality = 70;
  static const int maxBytesAllowed = 5 * 1024 * 1024; // 5 MB
  static const Duration uploadTimeout = Duration(seconds: 25);

  /// اختيار صورة مضغوطة من المعرض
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

  /// رفع بايتات صورة إلى Supabase Storage مع fallback تلقائي لحاوية `avatars`
  static Future<String> uploadBytes({
    required Uint8List bytes,
    required String path,
    String bucket = 'avatars',
    String fallbackBucket = 'avatars',
    String contentType = 'image/jpeg',
  }) async {
    if (bytes.lengthInBytes > maxBytesAllowed) {
      throw Exception('حجم الصورة كبير جداً (الحد الأقصى 5 ميجابايت)');
    }

    Future<String> tryBucket(String targetBucket) async {
      await supabase.storage
          .from(targetBucket)
          .uploadBinary(
            path,
            bytes,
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

  /// اختيار صورة ورفعها مباشرة مع عرض رسالة خطأ واضحة بالعربية عند الفشل
  static Future<String?> pickAndUpload(
    BuildContext context, {
    required String prefix,
    String bucket = 'avatars',
  }) async {
    try {
      final picked = await pickCompressedImage();
      if (picked == null) return null;
      final bytes = await picked.readAsBytes();
      final path = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      return await uploadBytes(
        bytes: bytes,
        path: path,
        bucket: bucket,
        fallbackBucket: 'avatars',
      );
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
