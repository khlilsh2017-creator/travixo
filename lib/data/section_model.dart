import 'package:flutter/material.dart';

/// مكتبة موسّعة من الأيقونات لاختيارها عند إضافة خدمات رئيسية أو أقسام جديدة
const Map<String, IconData> kSectionIcons = {
  'villa': Icons.villa_rounded,
  'chalet': Icons.chalet_rounded,
  'pool': Icons.pool_rounded,
  'beach': Icons.beach_access_rounded,
  'hotel': Icons.apartment_rounded,
  'holiday_village': Icons.holiday_village_rounded,
  'cabin': Icons.cabin_rounded,
  'house': Icons.house_rounded,
  'restaurant': Icons.restaurant_rounded,
  'cafe': Icons.local_cafe_rounded,
  'bakery': Icons.bakery_dining_rounded,
  'fastfood': Icons.fastfood_rounded,
  'car': Icons.directions_car_rounded,
  'bus': Icons.directions_bus_rounded,
  'taxi': Icons.local_taxi_rounded,
  'flight': Icons.flight_takeoff_rounded,
  'boat': Icons.directions_boat_rounded,
  'luggage': Icons.luggage_rounded,
  'tour': Icons.tour_rounded,
  'map': Icons.map_rounded,
  'park': Icons.park_rounded,
  'landscape': Icons.landscape_rounded,
  'museum': Icons.museum_rounded,
  'mosque': Icons.mosque_rounded,
  'event': Icons.celebration_rounded,
  'theater': Icons.theater_comedy_rounded,
  'music': Icons.music_note_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'store': Icons.storefront_rounded,
  'gift': Icons.card_giftcard_rounded,
  'camera': Icons.photo_camera_rounded,
  'spa': Icons.spa_rounded,
  'sport': Icons.sports_soccer_rounded,
  'fitness': Icons.fitness_center_rounded,
  'family': Icons.family_restroom_rounded,
  'child': Icons.child_friendly_rounded,
  'medical': Icons.local_hospital_rounded,
  'pharmacy': Icons.local_pharmacy_rounded,
  'delivery': Icons.delivery_dining_rounded,
  'currency': Icons.currency_exchange_rounded,
  'wifi': Icons.wifi_rounded,
  'star': Icons.auto_awesome_rounded,
  'offer': Icons.local_offer_rounded,
  'category': Icons.grid_view_rounded,
};

/// تسميات عربية للأيقونات لتسهيل الاختيار في لوحة الإدارة
const Map<String, String> kSectionIconLabels = {
  'villa': 'شاليه / فيلا',
  'chalet': 'شاليه جبلي',
  'pool': 'مسبح / منتجع',
  'beach': 'شاطئ / استراحة',
  'hotel': 'فندق',
  'holiday_village': 'قرية سياحية',
  'cabin': 'مخيم / كوخ',
  'house': 'شقق مفروشة',
  'restaurant': 'مطاعم',
  'cafe': 'مقاهي',
  'bakery': 'حلويات ومخابز',
  'fastfood': 'وجبات سريعة',
  'car': 'سيارات',
  'bus': 'باصات ونقل',
  'taxi': 'تاكسي',
  'flight': 'طيران',
  'boat': 'رحلات بحرية',
  'luggage': 'رحلات',
  'tour': 'مرشد سياحي',
  'map': 'خرائط',
  'park': 'حدائق ومنتزهات',
  'landscape': 'جبال وطبيعة',
  'museum': 'متاحف وتراث',
  'mosque': 'مساجد ومعالم',
  'event': 'فعاليات وحفلات',
  'theater': 'ترفيه',
  'music': 'موسيقى',
  'shopping': 'تسوق ومولات',
  'store': 'متاجر',
  'gift': 'هدايا وتذكارات',
  'camera': 'تصوير',
  'spa': 'سبا واستجمام',
  'sport': 'رياضة وملاعب',
  'fitness': 'نوادي صحية',
  'family': 'عائلات',
  'child': 'أطفال وألعاب',
  'medical': 'مستشفيات',
  'pharmacy': 'صيدليات',
  'delivery': 'توصيل',
  'currency': 'صرافة',
  'wifi': 'إنترنت واتصالات',
  'star': 'مميز / VIP',
  'offer': 'عروض',
  'category': 'قسم عام',
};

/// ألوان جاهزة موسّعة لاختيارها عند إنشاء خدمة أو قسم جديد
const List<String> kSectionColors = [
  '#F97316', // برتقالي
  '#0EA5E9', // أزرق سماوي
  '#10B981', // أخضر زمردي
  '#14B8A6', // فيروزي
  '#8B5CF6', // بنفسجي
  '#EC4899', // وردي
  '#EAB308', // ذهبي
  '#EF4444', // أحمر
  '#3B82F6', // أزرق ملكي
  '#6366F1', // نيلي
  '#84CC16', // أخضر ليموني
  '#D97706', // كهرماني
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

/// نموذج قسم / خدمة رئيسية مخصصة قابلة للإضافة والتحكم من لوحة الإدارة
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

/// إعدادات التحكم بالإضافة وصورة البانر الرئيسي
class AdditionControls {
  final bool globalAddingEnabled;
  final bool allowAddHotels;
  final bool allowAddResorts;
  final bool allowAddVehicles;
  final bool allowAddDrivers;
  final bool allowAddOffers;
  final bool allowAddCustomSections;
  final bool requireReviewBeforePublish;
  final String heroBannerUrl;

  const AdditionControls({
    this.globalAddingEnabled = true,
    this.allowAddHotels = true,
    this.allowAddResorts = true,
    this.allowAddVehicles = true,
    this.allowAddDrivers = true,
    this.allowAddOffers = true,
    this.allowAddCustomSections = true,
    this.requireReviewBeforePublish = false,
    this.heroBannerUrl = '',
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
    String? heroBannerUrl,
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
      heroBannerUrl: heroBannerUrl ?? this.heroBannerUrl,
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
        'hero_banner_url': heroBannerUrl,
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
      heroBannerUrl: m['hero_banner_url']?.toString() ?? '',
    );
  }
}
