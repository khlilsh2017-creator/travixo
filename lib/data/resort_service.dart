/// Travixo — خدمة وحدة المنتجعات والاستراحات
/// كل عمليات Supabase (قراءة/إضافة/تعديل/حذف/رفع صور/تدقيق) عبر هذه الخدمة.
/// مطابقة لاصطلاحات المشروع: استخدام عميل `supabase` العام من lib/supabase.dart

import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/resort_model.dart';
import '../supabase.dart';

class ResortService {
  static const String _resortsTable = 'resorts';
  static const String _unitsTable = 'resort_units';
  static const String _imagesBucket = 'resort-images';
  static const String _auditTable = 'audit_logs';

  // ==================== المنتجعات ====================

  Future<List<Resort>> fetchResorts() async {
    final res = await supabase
        .from(_resortsTable)
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res).map(Resort.fromMap).toList();
  }

  Future<Resort> createResort(Resort resort) async {
    final row = await supabase
        .from(_resortsTable)
        .insert(resort.toDbMap())
        .select()
        .single();
    await _log('resort_created', newVal: resort.name);
    return Resort.fromMap(Map<String, dynamic>.from(row));
  }

  Future<void> updateResort(String id, Resort resort) async {
    await supabase.from(_resortsTable).update(resort.toDbMap()).eq('id', id);
    await _log('resort_updated', newVal: resort.name);
  }

  Future<void> deleteResort(String id, {String name = ''}) async {
    // حذف الوحدات أولاً احتياطاً في حال عدم تفعيل ON DELETE CASCADE
    try {
      await supabase.from(_unitsTable).delete().eq('resort_id', id);
    } catch (_) {}
    await supabase.from(_resortsTable).delete().eq('id', id);
    await _log('resort_deleted', oldVal: name);
  }

  Future<void> toggleResortActive(String id, bool value) async {
    await supabase
        .from(_resortsTable)
        .update({'is_active': value})
        .eq('id', id);
  }

  Future<void> toggleResortFeatured(String id, bool value) async {
    await supabase
        .from(_resortsTable)
        .update({'is_featured': value})
        .eq('id', id);
  }

  // ==================== الوحدات ====================

  Future<List<ResortUnit>> fetchUnits(String resortId) async {
    final res = await supabase
        .from(_unitsTable)
        .select()
        .eq('resort_id', resortId)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(res)
        .map(ResortUnit.fromMap)
        .toList();
  }

  Future<ResortUnit> createUnit(ResortUnit unit) async {
    final row = await supabase
        .from(_unitsTable)
        .insert(unit.toDbMap())
        .select()
        .single();
    await _log('resort_unit_created',
        newVal: '${unit.name} @ ${unit.resortId}');
    return ResortUnit.fromMap(Map<String, dynamic>.from(row));
  }

  Future<void> updateUnit(String id, ResortUnit unit) async {
    await supabase.from(_unitsTable).update(unit.toDbMap()).eq('id', id);
    await _log('resort_unit_updated', newVal: unit.name);
  }

  Future<void> deleteUnit(String id, {String name = ''}) async {
    await supabase.from(_unitsTable).delete().eq('id', id);
    await _log('resort_unit_deleted', oldVal: name);
  }

  Future<void> toggleUnitAvailable(String id, bool value) async {
    await supabase
        .from(_unitsTable)
        .update({'is_available': value})
        .eq('id', id);
  }

  // ==================== الصور ====================

  /// رفع صورة إلى حاوية `resort-images` وإرجاع رابطها العام.
  /// [bytes] محتوى الصورة، [ext] الامتداد (jpg/png/webp...)
  Future<String> uploadImage({
    required String resortId,
    required Uint8List bytes,
    String ext = 'jpg',
  }) async {
    final path =
        'resorts/$resortId/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await supabase.storage.from(_imagesBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return supabase.storage.from(_imagesBucket).getPublicUrl(path);
  }

  // ==================== سجل التدقيق ====================

  /// تسجيل العملية في جدول audit_logs الموجود (فشل التدقيق لا يعطل العملية)
  Future<void> _log(String action, {String? oldVal, String? newVal}) async {
    try {
      await supabase.from(_auditTable).insert({
        'action': action,
        if (oldVal != null) 'old_value': oldVal,
        if (newVal != null) 'new_value': newVal,
      });
    } catch (_) {}
  }
}
