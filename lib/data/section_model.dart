import 'package:flutter/material.dart';

/// أيقونات جاهزة لاختيارها عند إنشاء قسم جديد
const Map<String, IconData> kSectionIcons = {
  'restaurant': Icons.restaurant_rounded,
  'cafe': Icons.local_cafe_rounded,
  'villa': Icons.villa_rounded,
  'event': Icons.celebration_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'guide': Icons.tour_rounded,
  'flight': Icons.flight_takeoff_rounded,
  'boat': Icons.directions_boat_rounded,
  'medical': Icons.local_hospital_rounded,
  'camp': Icons.cabin_rounded,
  'sport': Icons.sports_soccer_rounded,
  'camera': Icons.photo_camera_rounded,
  'star': Icons.auto_awesome_rounded,
  'category': Icons.grid_view_rounded,
};

/// ألوان جاهزة لاختيارها عند إنشاء قسم جديد
const List<String> kSectionColors = [
  '#F97316', // برتقالي
  '#0EA5E9', // أزرق سماوي
  '#10B981', // أخضر زمردي
  '#8B5CF6', // بنفسجي
  '#EC4899', // وردي
  '#EAB308', // ذهبي
  '#EF4444', // أحمر
  '#14B8A6', // فيروزي
];

Color parseHexColor(String hex, {Color fallback = const Color(0xFFF97316)}) {
  final clean = hex.replaceAll('#', '').trim();
  if (clean.length == 6) {
    final val = int.tryParse('FF$clean', radix: 16);
    if (val != null) return Color(val);
  } else if (clean.length == 8) {
    final val = int.tryParse(clean, radix: 16);
    if (val != null) return Color(val);
  }
  return fallback;
}

/// نموذج قسم مخصص قابل للإضافة والتحكم من لوحة الإدارة
class AppSection {
  final String id;
  final String nameAr;
  final String nameEn;
  final String description;
  final String iconKey;
  final String colorHex;
  final bool isActive;
  final bool allowAdding;
  final int sortOrder;
  final DateTime? createdAt;

  const AppSection({
    required this.id,
    required this.nameAr,
    this.nameEn = '',
    this.description = '',
    this.iconKey = 'category',
    this.colorHex = '#F97316',
    this.isActive = true,
    this.allowAdding = true,
    this.sortOrder = 0,
    this.createdAt,
  });

  String title(bool isArabic) =>
      isArabic ? nameAr : (nameEn.trim().isNotEmpty ? nameEn : nameAr);

  IconData get iconData => kSectionIcons[iconKey] ?? Icons.grid_view_rounded;

  Color get color => parseHexColor(colorHex);

  AppSection copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    String? description,
    String? iconKey,
    String? colorHex,
    bool? isActive,
    bool? allowAdding,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return AppSection(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      isActive: isActive ?? this.isActive,
      allowAdding: allowAdding ?? this.allowAdding,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toDbMap() => {
        'name_ar': nameAr,
        'name_en': nameEn,
        'description': description,
        'icon_key': iconKey,
        'color_hex': colorHex,
        'is_active': isActive,
        'allow_adding': allowAdding,
        'sort_order': sortOrder,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        ...toDbMap(),
        'created_at': createdAt?.toIso8601String(),
      };

  factory AppSection.fromMap(Map<String, dynamic> m) {
    return AppSection(
      id: m['id']?.toString() ?? '',
      nameAr: m['name_ar']?.toString() ?? '',
      nameEn: m['name_en']?.toString() ?? '',
      description: m['description']?.toString() ?? '',
      iconKey: m['icon_key']?.toString() ?? 'category',
      colorHex: m['color_hex']?.toString() ?? '#F97316',
      isActive: m['is_active'] != false,
      allowAdding: m['allow_adding'] != false,
      sortOrder: (m['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: m['created_at'] != null
          ? DateTime.tryParse(m['created_at'].toString())
          : null,
    );
  }
}

/// نموذج عنصر داخل قسم مخصص
class SectionItem {
  final String id;
  final String sectionId;
  final String title;
  final String city;
  final String description;
  final double priceYer;
  final String imageUrl;
  final String phone;
  final bool isActive;
  final bool isFeatured;
  final DateTime? createdAt;

  const SectionItem({
    required this.id,
    required this.sectionId,
    required this.title,
    this.city = '',
    this.description = '',
    this.priceYer = 0,
    this.imageUrl = '',
    this.phone = '',
    this.isActive = true,
    this.isFeatured = false,
    this.createdAt,
  });

  SectionItem copyWith({
    String? id,
    String? sectionId,
    String? title,
    String? city,
    String? description,
    double? priceYer,
    String? imageUrl,
    String? phone,
    bool? isActive,
    bool? isFeatured,
    DateTime? createdAt,
  }) {
    return SectionItem(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      title: title ?? this.title,
      city: city ?? this.city,
      description: description ?? this.description,
      priceYer: priceYer ?? this.priceYer,
      imageUrl: imageUrl ?? this.imageUrl,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toDbMap() => {
        'section_id': sectionId,
        'title': title,
        'city': city,
        'description': description,
        'price_yer': priceYer,
        'image_url': imageUrl,
        'phone': phone,
        'is_active': isActive,
        'is_featured': isFeatured,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        ...toDbMap(),
        'created_at': createdAt?.toIso8601String(),
      };

  factory SectionItem.fromMap(Map<String, dynamic> m) {
    return SectionItem(
      id: m['id']?.toString() ?? '',
      sectionId: m['section_id']?.toString() ?? '',
      title: m['title']?.toString() ?? '',
      city: m['city']?.toString() ?? '',
      description: m['description']?.toString() ?? '',
      priceYer: (m['price_yer'] as num?)?.toDouble() ?? 0,
      imageUrl: m['image_url']?.toString() ?? '',
      phone: m['phone']?.toString() ?? '',
      isActive: m['is_active'] != false,
      isFeatured: m['is_featured'] == true,
      createdAt: m['created_at'] != null
          ? DateTime.tryParse(m['created_at'].toString())
          : null,
    );
  }
}

/// إعدادات التحكم بالإضافة على مستوى التطبيق والأقسام
class AdditionControls {
  final bool globalAddingEnabled;
  final bool allowAddHotels;
  final bool allowAddResorts;
  final bool allowAddVehicles;
  final bool allowAddDrivers;
  final bool allowAddOffers;
  final bool allowAddCustomSections;
  final bool requireReviewBeforePublish;

  const AdditionControls({
    this.globalAddingEnabled = true,
    this.allowAddHotels = true,
    this.allowAddResorts = true,
    this.allowAddVehicles = true,
    this.allowAddDrivers = true,
    this.allowAddOffers = true,
    this.allowAddCustomSections = true,
    this.requireReviewBeforePublish = false,
  });

  bool get canAddHotels => globalAddingEnabled && allowAddHotels;
  bool get canAddResorts => globalAddingEnabled && allowAddResorts;
  bool get canAddVehicles => globalAddingEnabled && allowAddVehicles;
  bool get canAddDrivers => globalAddingEnabled && allowAddDrivers;
  bool get canAddOffers => globalAddingEnabled && allowAddOffers;
  bool get canAddCustomSections =>
      globalAddingEnabled && allowAddCustomSections;

  AdditionControls copyWith({
    bool? globalAddingEnabled,
    bool? allowAddHotels,
    bool? allowAddResorts,
    bool? allowAddVehicles,
    bool? allowAddDrivers,
    bool? allowAddOffers,
    bool? allowAddCustomSections,
    bool? requireReviewBeforePublish,
  }) {
    return AdditionControls(
      globalAddingEnabled: globalAddingEnabled ?? this.globalAddingEnabled,
      allowAddHotels: allowAddHotels ?? this.allowAddHotels,
      allowAddResorts: allowAddResorts ?? this.allowAddResorts,
      allowAddVehicles: allowAddVehicles ?? this.allowAddVehicles,
      allowAddDrivers: allowAddDrivers ?? this.allowAddDrivers,
      allowAddOffers: allowAddOffers ?? this.allowAddOffers,
      allowAddCustomSections:
          allowAddCustomSections ?? this.allowAddCustomSections,
      requireReviewBeforePublish:
          requireReviewBeforePublish ?? this.requireReviewBeforePublish,
    );
  }

  Map<String, dynamic> toJson() => {
        'global_adding_enabled': globalAddingEnabled,
        'allow_add_hotels': allowAddHotels,
        'allow_add_resorts': allowAddResorts,
        'allow_add_vehicles': allowAddVehicles,
        'allow_add_drivers': allowAddDrivers,
        'allow_add_offers': allowAddOffers,
        'allow_add_custom_sections': allowAddCustomSections,
        'require_review_before_publish': requireReviewBeforePublish,
      };

  factory AdditionControls.fromMap(Map<String, dynamic> m) {
    return AdditionControls(
      globalAddingEnabled: m['global_adding_enabled'] != false,
      allowAddHotels: m['allow_add_hotels'] != false,
      allowAddResorts: m['allow_add_resorts'] != false,
      allowAddVehicles: m['allow_add_vehicles'] != false,
      allowAddDrivers: m['allow_add_drivers'] != false,
      allowAddOffers: m['allow_add_offers'] != false,
      allowAddCustomSections: m['allow_add_custom_sections'] != false,
      requireReviewBeforePublish: m['require_review_before_publish'] == true,
    );
  }
}
