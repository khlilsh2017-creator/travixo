/// Travixo — نماذج وحدة المنتجعات والاستراحات
/// تطابق جداول Supabase: `resorts` و `resort_units`
/// التحليل دفاعي (كل حقل له قيمة افتراضية) حتى لا تتعطل الشاشة
/// إذا كان أي عمود مفقوداً أو قيمته null في قاعدة البيانات.

import 'dart:convert';

class Resort {
  final String id;
  final String name;
  final String description;
  final String city;
  final String location;
  final String phone;
  final String whatsapp;
  final double priceFrom;
  final List<String> images;
  final List<String> amenities;
  final bool isActive;
  final bool isFeatured;
  final double rating;
  final int reviewsCount;
  final DateTime? createdAt;

  Resort({
    required this.id,
    required this.name,
    this.description = '',
    this.city = '',
    this.location = '',
    this.phone = '',
    this.whatsapp = '',
    this.priceFrom = 0,
    List<String>? images,
    List<String>? amenities,
    this.isActive = true,
    this.isFeatured = false,
    this.rating = 0,
    this.reviewsCount = 0,
    this.createdAt,
  })  : images = images ?? const [],
        amenities = amenities ?? const [];

  /// أول صورة متاحة كغلاف للبطاقة
  String? get coverImage => images.isEmpty ? null : images.first;

  factory Resort.fromMap(Map<String, dynamic> m) => Resort(
        id: (m['id'] ?? '').toString(),
        name: (m['name'] ?? 'بدون اسم').toString(),
        description: (m['description'] ?? '').toString(),
        city: (m['city'] ?? '').toString(),
        location: (m['location'] ?? '').toString(),
        phone: (m['phone'] ?? '').toString(),
        whatsapp: (m['whatsapp'] ?? '').toString(),
        priceFrom: _toDouble(m['price_from']),
        images: _toStringList(m['images']),
        amenities: _toStringList(m['amenities']),
        isActive: m['is_active'] == null ? true : m['is_active'] == true,
        isFeatured: m['is_featured'] == true,
        rating: _toDouble(m['rating']),
        reviewsCount: _toInt(m['reviews_count']),
        createdAt: m['created_at'] == null
            ? null
            : DateTime.tryParse(m['created_at'].toString()),
      );

  /// الحقول المرسلة إلى Supabase عند الإنشاء والتعديل.
  /// الحقول الاختيارية الفارغة تُحذف من الحمولة لتفادي أعمدة غير موجودة.
  Map<String, dynamic> toDbMap() => {
        'name': name,
        'description': description,
        'city': city,
        'phone': phone,
        'price_from': priceFrom,
        'images': images,
        'amenities': amenities,
        'is_active': isActive,
        'is_featured': isFeatured,
        if (rating > 0) 'rating': rating,
        if (location.isNotEmpty) 'location': location,
        if (whatsapp.isNotEmpty) 'whatsapp': whatsapp,
      };

  Resort copyWith({
    String? id,
    String? name,
    String? description,
    String? city,
    String? location,
    String? phone,
    String? whatsapp,
    double? priceFrom,
    List<String>? images,
    List<String>? amenities,
    bool? isActive,
    bool? isFeatured,
    double? rating,
    int? reviewsCount,
    DateTime? createdAt,
  }) =>
      Resort(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        city: city ?? this.city,
        location: location ?? this.location,
        phone: phone ?? this.phone,
        whatsapp: whatsapp ?? this.whatsapp,
        priceFrom: priceFrom ?? this.priceFrom,
        images: images ?? this.images,
        amenities: amenities ?? this.amenities,
        isActive: isActive ?? this.isActive,
        isFeatured: isFeatured ?? this.isFeatured,
        rating: rating ?? this.rating,
        reviewsCount: reviewsCount ?? this.reviewsCount,
        createdAt: createdAt ?? this.createdAt,
      );

  // ==================== أدوات تحليل آمنة ====================

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  static int _toInt(dynamic v) {
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  /// يقبل jsonb (قائمة)، أو نص JSON، أو نص مفصول بفواصل
  static List<String> _toStringList(dynamic v) {
    if (v is List) {
      return v.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    }
    if (v is String && v.trim().isNotEmpty) {
      final t = v.trim();
      if (t.startsWith('[')) {
        try {
          final decoded = jsonDecode(t);
          if (decoded is List) {
            return decoded
                .map((e) => e.toString())
                .where((s) => s.isNotEmpty)
                .toList();
          }
        } catch (_) {}
      }
      return t
          .split(RegExp('[،,]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }
}

class ResortUnit {
  /// تسميات أنواع الوحدات المعروضة في النماذج
  static const Map<String, String> typeLabels = {
    'room': 'غرفة',
    'studio': 'استوديو',
    'suite': 'جناح',
    'villa': 'فيلا',
    'chalet': 'شاليه',
    'hall': 'قاعة مناسبات',
    'camp': 'مخيم',
  };

  final String id;
  final String resortId;
  final String name;
  final String unitType;
  final int capacity;
  final int bedrooms;
  final double pricePerNight;
  final String description;
  final List<String> images;
  final bool isAvailable;
  final DateTime? createdAt;

  ResortUnit({
    required this.id,
    required this.resortId,
    required this.name,
    this.unitType = 'room',
    this.capacity = 2,
    this.bedrooms = 1,
    this.pricePerNight = 0,
    this.description = '',
    List<String>? images,
    this.isAvailable = true,
    this.createdAt,
  }) : images = images ?? const [];

  String get typeLabel => typeLabels[unitType] ?? unitType;

  factory ResortUnit.fromMap(Map<String, dynamic> m) => ResortUnit(
        id: (m['id'] ?? '').toString(),
        resortId: (m['resort_id'] ?? '').toString(),
        name: (m['name'] ?? 'بدون اسم').toString(),
        unitType: (m['unit_type'] ?? 'room').toString(),
        capacity: _toInt(m['capacity'], 2),
        bedrooms: _toInt(m['bedrooms'], 1),
        pricePerNight: _toDouble(m['price_per_night']),
        description: (m['description'] ?? '').toString(),
        images: _toStringList(m['images']),
        isAvailable:
            m['is_available'] == null ? true : m['is_available'] == true,
        createdAt: m['created_at'] == null
            ? null
            : DateTime.tryParse(m['created_at'].toString()),
      );

  Map<String, dynamic> toDbMap() => {
        'resort_id': resortId,
        'name': name,
        'unit_type': unitType,
        'capacity': capacity,
        'bedrooms': bedrooms,
        'price_per_night': pricePerNight,
        'description': description,
        'images': images,
        'is_available': isAvailable,
      };

  ResortUnit copyWith({
    String? id,
    String? resortId,
    String? name,
    String? unitType,
    int? capacity,
    int? bedrooms,
    double? pricePerNight,
    String? description,
    List<String>? images,
    bool? isAvailable,
    DateTime? createdAt,
  }) =>
      ResortUnit(
        id: id ?? this.id,
        resortId: resortId ?? this.resortId,
        name: name ?? this.name,
        unitType: unitType ?? this.unitType,
        capacity: capacity ?? this.capacity,
        bedrooms: bedrooms ?? this.bedrooms,
        pricePerNight: pricePerNight ?? this.pricePerNight,
        description: description ?? this.description,
        images: images ?? this.images,
        isAvailable: isAvailable ?? this.isAvailable,
        createdAt: createdAt ?? this.createdAt,
      );

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  static int _toInt(dynamic v, [int fallback = 0]) {
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }

  static List<String> _toStringList(dynamic v) {
    if (v is List) {
      return v.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    }
    if (v is String && v.trim().isNotEmpty) {
      return v
          .split(RegExp('[،,]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }
}
