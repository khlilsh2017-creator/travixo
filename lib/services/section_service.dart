import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/section_model.dart';
import '../supabase.dart';

/// خدمة إدارة الأقسام المخصصة وعناصرها والتحكم بالإضافة.
/// تتصل بـ Supabase وتحتفظ بنسخة محلية احتياطية في SharedPreferences
/// بحيث تعمل فوراً حتى قبل إنشاء الجداول أو عند انقطاع الإنترنت.
class SectionService {
  static const String _sectionsTable = 'app_sections';
  static const String _itemsTable = 'section_items';
  static const String _settingsTable = 'app_settings';
  static const String _controlsKey = 'addition_controls';

  static const String _localSectionsKey = 'travixo_custom_sections_v1';
  static const String _localItemsPrefix = 'travixo_section_items_v1_';
  static const String _localControlsKey = 'travixo_addition_controls_v1';
  static const String _seededKey = 'travixo_seeded_default_sections_v1';

  static final List<AppSection> _defaultSections = [
    const AppSection(
      id: 'sec_chalets_default',
      nameAr: 'شاليهات',
      nameEn: 'Chalets',
      description: 'أفضل الشاليهات والاستراحات العائلية الخاصة',
      iconKey: 'villa',
      colorHex: '#0EA5E9',
      isActive: true,
      allowAdding: true,
      sortOrder: 0,
    ),
  ];

  // ==================== الأقسام ====================

  Future<List<AppSection>> fetchSections(SharedPreferences prefs) async {
    try {
      final rows = await supabase
          .from(_sectionsTable)
          .select()
          .order('sort_order', ascending: true)
          .order('created_at', ascending: true);
      final list = List<Map<String, dynamic>>.from(rows as List)
          .map(AppSection.fromMap)
          .toList();
      if (list.isEmpty) {
        final local = loadLocalSections(prefs);
        if (local.isNotEmpty) return local;
      }
      await _saveLocalSections(prefs, list);
      return list;
    } catch (_) {
      return loadLocalSections(prefs);
    }
  }

  List<AppSection> loadLocalSections(SharedPreferences prefs) {
    final raw = prefs.getString(_localSectionsKey);
    if (raw == null || raw.isEmpty) {
      if (prefs.getBool(_seededKey) != true) {
        prefs.setBool(_seededKey, true);
        prefs.setString(
          _localSectionsKey,
          jsonEncode(_defaultSections.map((s) => s.toJson()).toList()),
        );
        return List<AppSection>.from(_defaultSections);
      }
      return [];
    }
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => AppSection.fromMap(Map<String, dynamic>.from(e)))
          .toList();
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveLocalSections(
      SharedPreferences prefs, List<AppSection> sections) async {
    await prefs.setString(
      _localSectionsKey,
      jsonEncode(sections.map((s) => s.toJson()).toList()),
    );
  }

  Future<AppSection> createSection(
      SharedPreferences prefs, AppSection section) async {
    AppSection created;
    try {
      final row = await supabase
          .from(_sectionsTable)
          .insert(section.toDbMap())
          .select()
          .single();
      created = AppSection.fromMap(Map<String, dynamic>.from(row));
    } catch (_) {
      created = section.copyWith(
        id: 'sec_${DateTime.now().millisecondsSinceEpoch}',
        createdAt: DateTime.now(),
      );
    }
    final local = loadLocalSections(prefs)..add(created);
    await _saveLocalSections(prefs, local);
    return created;
  }

  Future<AppSection> updateSection(
      SharedPreferences prefs, AppSection section) async {
    try {
      await supabase
          .from(_sectionsTable)
          .update(section.toDbMap())
          .eq('id', section.id);
    } catch (_) {}
    final local = loadLocalSections(prefs);
    final idx = local.indexWhere((s) => s.id == section.id);
    if (idx != -1) {
      local[idx] = section;
    } else {
      local.add(section);
    }
    await _saveLocalSections(prefs, local);
    return section;
  }

  Future<void> deleteSection(SharedPreferences prefs, String sectionId) async {
    try {
      await supabase.from(_itemsTable).delete().eq('section_id', sectionId);
    } catch (_) {}
    try {
      await supabase.from(_sectionsTable).delete().eq('id', sectionId);
    } catch (_) {}
    final local = loadLocalSections(prefs)
      ..removeWhere((s) => s.id == sectionId);
    await _saveLocalSections(prefs, local);
    await prefs.remove('$_localItemsPrefix$sectionId');
  }

  // ==================== عناصر القسم ====================

  Future<List<SectionItem>> fetchItems(
      SharedPreferences prefs, String sectionId) async {
    try {
      final rows = await supabase
          .from(_itemsTable)
          .select()
          .eq('section_id', sectionId)
          .order('created_at', ascending: false);
      final list = List<Map<String, dynamic>>.from(rows as List)
          .map(SectionItem.fromMap)
          .toList();
      await _saveLocalItems(prefs, sectionId, list);
      return list;
    } catch (_) {
      return loadLocalItems(prefs, sectionId);
    }
  }

  List<SectionItem> loadLocalItems(SharedPreferences prefs, String sectionId) {
    final raw = prefs.getString('$_localItemsPrefix$sectionId');
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => SectionItem.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveLocalItems(
      SharedPreferences prefs, String sectionId, List<SectionItem> items) async {
    await prefs.setString(
      '$_localItemsPrefix$sectionId',
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<SectionItem> createItem(
      SharedPreferences prefs, SectionItem item) async {
    SectionItem created;
    try {
      final row = await supabase
          .from(_itemsTable)
          .insert(item.toDbMap())
          .select()
          .single();
      created = SectionItem.fromMap(Map<String, dynamic>.from(row));
    } catch (_) {
      created = item.copyWith(
        id: 'item_${DateTime.now().millisecondsSinceEpoch}',
        createdAt: DateTime.now(),
      );
    }
    final local = loadLocalItems(prefs, item.sectionId)..insert(0, created);
    await _saveLocalItems(prefs, item.sectionId, local);
    return created;
  }

  Future<SectionItem> updateItem(
      SharedPreferences prefs, SectionItem item) async {
    try {
      await supabase
          .from(_itemsTable)
          .update(item.toDbMap())
          .eq('id', item.id);
    } catch (_) {}
    final local = loadLocalItems(prefs, item.sectionId);
    final idx = local.indexWhere((e) => e.id == item.id);
    if (idx != -1) {
      local[idx] = item;
    } else {
      local.insert(0, item);
    }
    await _saveLocalItems(prefs, item.sectionId, local);
    return item;
  }

  Future<void> deleteItem(
      SharedPreferences prefs, String sectionId, String itemId) async {
    try {
      await supabase.from(_itemsTable).delete().eq('id', itemId);
    } catch (_) {}
    final local = loadLocalItems(prefs, sectionId)
      ..removeWhere((e) => e.id == itemId);
    await _saveLocalItems(prefs, sectionId, local);
  }

  // ==================== إعدادات التحكم بالإضافة ====================

  AdditionControls loadLocalControls(SharedPreferences prefs) {
    final raw = prefs.getString(_localControlsKey);
    if (raw == null || raw.isEmpty) return const AdditionControls();
    try {
      return AdditionControls.fromMap(
          Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const AdditionControls();
    }
  }

  Future<AdditionControls> fetchControls(SharedPreferences prefs) async {
    try {
      final row = await supabase
          .from(_settingsTable)
          .select()
          .eq('key', _controlsKey)
          .maybeSingle();
      if (row != null && row['value'] != null) {
        final map = row['value'] is Map
            ? Map<String, dynamic>.from(row['value'] as Map)
            : Map<String, dynamic>.from(
                jsonDecode(row['value'].toString()) as Map);
        final controls = AdditionControls.fromMap(map);
        await prefs.setString(_localControlsKey, jsonEncode(controls.toJson()));
        return controls;
      }
    } catch (_) {}
    return loadLocalControls(prefs);
  }

  Future<void> saveControls(
      SharedPreferences prefs, AdditionControls controls) async {
    await prefs.setString(_localControlsKey, jsonEncode(controls.toJson()));
    try {
      await supabase.from(_settingsTable).upsert({
        'key': _controlsKey,
        'value': controls.toJson(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }
}
