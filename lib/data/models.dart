
/// Travixo — Data Models (Phase 1)
/// كل النماذج جاهزة للربط بـ Backend حقيقي مستقبلاً ( toJson / fromJson )

enum Availability { available, limited, comingSoon, unavailable }
enum ServiceType { localRide, rentCar, hotel, airport, tour, package }
enum BookingStatus { pending, confirmed, assigned, active, completed, cancelled, refunded }
enum PaymentMethod { wallet, cash, kuraimi, digitalWallet }
enum TxStatus { pending, completed, failed, refunded }
enum Membership { basic, priority, vip }

class AppUser {
  final String id;
  final String firstName, secondName;
  final int age;
  final String? phone, email, photoUrl;
  final String role; // customer | developer
  final Membership membership;
  final bool demo;

  AppUser({
    required this.id,
    required this.firstName,
    required this.secondName,
    required this.age,
    this.phone,
    this.email,
    this.photoUrl,
    this.role = 'customer',
    this.membership = Membership.basic,
    this.demo = true,
  });

  String get fullName => '$firstName $secondName';

  Map<String, dynamic> toJson() => {
        'id': id, 'firstName': firstName, 'secondName': secondName, 'age': age,
        'phone': phone, 'email': email, 'photoUrl': photoUrl, 'role': role,
        'membership': membership.name, 'demo': demo,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'], firstName: j['firstName'] ?? '', secondName: j['secondName'] ?? '',
        age: (j['age'] as num?)?.toInt() ?? 0,
        phone: j['phone'], email: j['email'], photoUrl: j['photoUrl'],
        role: j['role'] ?? 'customer',
        membership: Membership.values.firstWhere((m) => m.name == j['membership'],
            orElse: () => Membership.basic),
        demo: j['demo'] ?? true,
      );
}

/// صور موثوقة وسريعة التحميل (مضغوطة w=700-800) — تُستبدل بصور الشركاء عند الإطلاق
const Map<String, String> kProvinceImgs = {
  'sanaa': 'https://images.unsplash.com/photo-1548013146-72479768bada?auto=format&fit=crop&w=800&q=75',
  'aden': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=800&q=75',
  'taiz': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=800&q=75',
  'hadramout': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?auto=format&fit=crop&w=800&q=75',
  'hadramaut_alt': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?auto=format&fit=crop&w=800&q=75',
  'hodeidah': 'https://images.unsplash.com/photo-1519046904884-53103b34b206?auto=format&fit=crop&w=800&q=75',
  'ibb': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=800&q=75',
  'dhamar': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=800&q=75',
  'marib': 'https://images.unsplash.com/photo-1473580044384-7ba9967e16a0?auto=format&fit=crop&w=800&q=75',
  'lahij': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=800&q=75',
  'hajjah': 'https://images.unsplash.com/photo-1548013146-72479768bada?auto=format&fit=crop&w=800&q=75',
  'amran': 'https://images.unsplash.com/photo-1548013146-72479768bada?auto=format&fit=crop&w=800&q=75',
  'sadah': 'https://images.unsplash.com/photo-1548013146-72479768bada?auto=format&fit=crop&w=800&q=75',
  'shabwa': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?auto=format&fit=crop&w=800&q=75',
  'abyan': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=800&q=75',
  'socotra': 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=800&q=75',
  'mahrah': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?auto=format&fit=crop&w=800&q=75',
  'jawf': 'https://images.unsplash.com/photo-1473580044384-7ba9967e16a0?auto=format&fit=crop&w=800&q=75',
  'bayda': 'https://images.unsplash.com/photo-1473580044384-7ba9967e16a0?auto=format&fit=crop&w=800&q=75',
  'dhale': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=800&q=75',
  'rima': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=800&q=75',
};

/// التحقق من أن رابط الصورة صالح وليس من الروابط المنتهية القديمة
bool isUsableImageUrl(String? url) {
  if (url == null) return false;
  final u = url.trim();
  if (u.isEmpty) return false;
  if (!u.startsWith('http://') && !u.startsWith('https://')) return false;
  if (u.contains('z-cdn.chatglm.cn')) return false;
  return true;
}

String hotelImg(String provinceId, int index) =>
    kProvinceImgs[provinceId] ?? kDemoImg;

/// صور السيارات — مضغوطة وسريعة التحميل
const Map<String, String> kCarImgs = {
  'c1': 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=700&q=75',
  'c2': 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=700&q=75',
  'c3': 'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=700&q=75',
  'c4': 'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=700&q=75',
  'c5': 'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=700&q=75',
  'c6': 'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?auto=format&fit=crop&w=700&q=75',
  'c7': 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=700&q=75',
  'r1': 'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=700&q=75',
  'r2': 'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=700&q=75',
  'r3': 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=700&q=75',
  'r4': 'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?auto=format&fit=crop&w=700&q=75',
  'r5': 'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=700&q=75',
};

String carImg(String carId) => kCarImgs[carId] ?? kCarImgs['c1']!;

const String kDemoImg = 'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=700&q=75';

/// صور الفنادق الموثّقة — مضغوطة وسريعة التحميل
const Map<String, String> kHotelImgs = {
  'h1': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=700&q=75',
  'h2': 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=700&q=75',
  'h3': 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?auto=format&fit=crop&w=700&q=75',
  'h4': 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=700&q=75',
  'h5': 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=700&q=75',
  'h6': 'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?auto=format&fit=crop&w=700&q=75',
  'h7': 'https://images.unsplash.com/photo-1564501049412-61c2a3083791?auto=format&fit=crop&w=700&q=75',
  'h8': 'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?auto=format&fit=crop&w=700&q=75',
  'rh1': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=700&q=75',
  'rh2': 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=700&q=75',
  'rh3': 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?auto=format&fit=crop&w=700&q=75',
  'rh4': 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=700&q=75',
  'rh5': 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=700&q=75',
  'rh6': 'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?auto=format&fit=crop&w=700&q=75',
  'rh7': 'https://images.unsplash.com/photo-1564501049412-61c2a3083791?auto=format&fit=crop&w=700&q=75',
  'rh8': 'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?auto=format&fit=crop&w=700&q=75',
  'rh9': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=700&q=75',
  'rh10': 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=700&q=75',
  'rh11': 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?auto=format&fit=crop&w=700&q=75',
  'rh12': 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=700&q=75',
  'rh13': 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=700&q=75',
  'rh14': 'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?auto=format&fit=crop&w=700&q=75',
  'rh15': 'https://images.unsplash.com/photo-1564501049412-61c2a3083791?auto=format&fit=crop&w=700&q=75',
};

/// صور أفضل الأماكن السياحية — مضغوطة وسريعة التحميل
const Map<String, String> kPlaceImgs = {
  'p1': 'https://images.unsplash.com/photo-1548013146-72479768bada?auto=format&fit=crop&w=700&q=75',
  'p2': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=700&q=75',
  'p3': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=700&q=75',
  'p4': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?auto=format&fit=crop&w=700&q=75',
  'p5': 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=700&q=75',
  'p6': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=700&q=75',
  'p7': 'https://images.unsplash.com/photo-1519046904884-53103b34b206?auto=format&fit=crop&w=700&q=75',
  'p8': 'https://images.unsplash.com/photo-1473580044384-7ba9967e16a0?auto=format&fit=crop&w=700&q=75',
  'p9': 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?auto=format&fit=crop&w=700&q=75',
  'p10': 'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?auto=format&fit=crop&w=700&q=75',
  'p11': 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=700&q=75',
  'p12': 'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?auto=format&fit=crop&w=700&q=75',
  'p13': 'https://images.unsplash.com/photo-1519046904884-53103b34b206?auto=format&fit=crop&w=700&q=75',
  'p14': 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=700&q=75',
  'p15': 'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?auto=format&fit=crop&w=700&q=75',
  'p16': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=700&q=75',
  'p17': 'https://images.unsplash.com/photo-1548013146-72479768bada?auto=format&fit=crop&w=700&q=75',
  'p18': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=700&q=75',
};
class Province {
  final String id;
  final Availability status;
  const Province(this.id, this.status);

  String img() => kProvinceImgs[id] ?? kDemoImg;
}

class Hotel {
  final String id, name;
  final String provinceId, cityId;
  final double rating;
  final int reviewsCount;
  final String description;
  final List<String> amenities;
  final List<HotelRoom> rooms;
  final bool verified; // موثّق = بيانات حقيقية، غير موثّق = Demo
  final double lat, lng;
  final String? imageUrl;

  /// صورة الفندق — من قاعدة البيانات إن وُجدت، وإلا المحلية
  String img() => isUsableImageUrl(imageUrl)
      ? imageUrl!.trim()
      : (kHotelImgs[id] ?? hotelImg(provinceId, id.hashCode.abs()));

  const Hotel({
    required this.id,
    required this.name,
    required this.provinceId,
    required this.cityId,
    required this.rating,
    required this.reviewsCount,
    required this.description,
    required this.amenities,
    required this.rooms,
    this.verified = false,
    this.lat = 0,
    this.lng = 0,
    this.imageUrl,
  });

  Availability get availability => rooms.any((r) => r.available)
      ? Availability.available
      : Availability.limited;
}

class HotelRoom {
  final String id, name, typeId, bedType;
  final double pricePerNightYer;
  final int capacity;
  final List<String> amenities;
  final bool available;

  const HotelRoom({
    required this.id,
    required this.name,
    required this.typeId,
    required this.bedType,
    required this.pricePerNightYer,
    required this.capacity,
    required this.amenities,
    this.available = true,
  });
}

class Car {
  final String id, name, categoryId;
  final int year, seats;
  final double pricePerDayYer;
  final bool withDriver; // true = نقل مع سائق، false = تأجير
  final String transmission, fuel;
  final Availability status;
  final String? driverName;
  final double driverRating;
  final String? imageUrl;

  String img() => isUsableImageUrl(imageUrl)
      ? imageUrl!.trim()
      : carImg(id);

  const Car({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.year,
    required this.seats,
    required this.pricePerDayYer,
    required this.withDriver,
    this.transmission = 'Automatic',
    this.fuel = 'Petrol',
    this.status = Availability.available,
    this.driverName,
    this.driverRating = 4.8,
    this.imageUrl,
  });
}

class Tour {
  final String id, name, provinceId;
  final int days;
  final double priceYer;
  final List<String> includes, excludes;
  final List<TourDay> plan;
  final int seatsLeft;

  const Tour({
    required this.id,
    required this.name,
    required this.provinceId,
    required this.days,
    required this.priceYer,
    required this.includes,
    required this.excludes,
    required this.plan,
    this.seatsLeft = 8,
  });
}

class TourDay {
  final String day, title, details;
  const TourDay(this.day, this.title, this.details);
}

class Offer {
  final String id, title, subtitle;
  final ServiceType service;
  final String targetId;
  final int discountPercent;
  final String? imageUrl;

  const Offer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.service,
    required this.targetId,
    required this.discountPercent,
    this.imageUrl,
  });
}

class Booking {
  final String id;
  final ServiceType service;
  final String title;
  final String provinceId, cityId;
  final String dateText;
  final double totalYer;
  final PaymentMethod payment;
  final BookingStatus status;
  final String createdAt;
  final Map<String, dynamic> details;

  Booking({
    required this.id,
    required this.service,
    required this.title,
    required this.provinceId,
    required this.cityId,
    required this.dateText,
    required this.totalYer,
    required this.payment,
    this.status = BookingStatus.confirmed,
    required this.createdAt,
    this.details = const {},
  });

  bool get isUpcoming =>
      status == BookingStatus.confirmed || status == BookingStatus.pending;
  bool get isActive => status == BookingStatus.active;

  Map<String, dynamic> toJson() => {
        'id': id, 'service': service.name, 'title': title,
        'provinceId': provinceId, 'cityId': cityId, 'dateText': dateText,
        'totalYer': totalYer, 'payment': payment.name, 'status': status.name,
        'createdAt': createdAt, 'details': details,
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'],
        service: ServiceType.values.firstWhere((s) => s.name == j['service'],
            orElse: () => ServiceType.localRide),
        title: j['title'] ?? '',
        provinceId: j['provinceId'] ?? '',
        cityId: j['cityId'] ?? '',
        dateText: j['dateText'] ?? '',
        totalYer: (j['totalYer'] as num?)?.toDouble() ?? 0,
        payment: PaymentMethod.values.firstWhere((p) => p.name == j['payment'],
            orElse: () => PaymentMethod.cash),
        status: BookingStatus.values.firstWhere((s) => s.name == j['status'],
            orElse: () => BookingStatus.confirmed),
        createdAt: j['createdAt'] ?? '',
        details: Map<String, dynamic>.from(j['details'] ?? {}),
      );
}

class WalletTx {
  final String id, reason, createdAt;
  final double amountYer;
  final TxStatus status;

  WalletTx({
    required this.id,
    required this.reason,
    required this.amountYer,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id, 'reason': reason, 'amountYer': amountYer,
        'status': status.name, 'createdAt': createdAt,
      };

  factory WalletTx.fromJson(Map<String, dynamic> j) => WalletTx(
        id: j['id'], reason: j['reason'] ?? '',
        amountYer: (j['amountYer'] as num?)?.toDouble() ?? 0,
        status: TxStatus.values.firstWhere((s) => s.name == j['status'],
            orElse: () => TxStatus.completed),
        createdAt: j['createdAt'] ?? '',
      );
}

class Review {
  final String id, targetId, userName, comment;
  final int stars;

  const Review({
    required this.id,
    required this.targetId,
    required this.userName,
    required this.stars,
    this.comment = '',
  });
}
