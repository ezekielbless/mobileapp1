class Design {
  final String id;
  final String title;
  final String? description;
  final String category;
  final String imageURL;
  final bool isCustomizable;
  final List<String> tags;
  final double? price;
  final DateTime createdAt;

  Design({required this.id, required this.title, this.description,
    required this.category, required this.imageURL,
    this.isCustomizable = true, this.tags = const [],
    this.price, required this.createdAt});

  factory Design.fromJson(Map<String, dynamic> j) => Design(
    id: j['_id'] ?? '',
    title: j['title'] ?? '',
    description: j['description'],
    category: j['category'] ?? '',
    imageURL: j['imageURL'] ?? '',
    isCustomizable: j['isCustomizable'] ?? true,
    tags: List<String>.from(j['tags'] ?? []),
    price: (j['price'] as num?)?.toDouble(),
    createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
  );
}

class Measurements {
  final double? bust, waist, hips, length, shoulder, sleeve;
  Measurements({this.bust, this.waist, this.hips, this.length, this.shoulder, this.sleeve});

  factory Measurements.fromJson(Map<String, dynamic>? j) {
    if (j == null) return Measurements();
    return Measurements(
      bust: (j['bust'] as num?)?.toDouble(),
      waist: (j['waist'] as num?)?.toDouble(),
      hips: (j['hips'] as num?)?.toDouble(),
      length: (j['length'] as num?)?.toDouble(),
      shoulder: (j['shoulder'] as num?)?.toDouble(),
      sleeve: (j['sleeve'] as num?)?.toDouble(),
    );
  }
}

class CustomOrder {
  final String id;
  final String? designTitle, designImageURL;
  final String customerName, email;
  final String? phone, selectedColor, size, fabricType;
  final String? sleeveStyle, neckDesign, customNotes, referenceImageURL;
  final Measurements measurements;
  final String status;
  final String? adminResponse;
  final DateTime dateSubmitted, lastUpdated;

  CustomOrder({required this.id, this.designTitle, this.designImageURL,
    required this.customerName, required this.email, this.phone,
    this.selectedColor, this.size, this.fabricType, this.sleeveStyle,
    this.neckDesign, this.customNotes, this.referenceImageURL,
    required this.measurements, required this.status, this.adminResponse,
    required this.dateSubmitted, required this.lastUpdated});

  factory CustomOrder.fromJson(Map<String, dynamic> j) {
    final d = j['designId'];
    return CustomOrder(
      id: j['_id'] ?? '',
      designTitle:    d is Map ? d['title']    : null,
      designImageURL: d is Map ? d['imageURL'] : null,
      customerName: j['customerName'] ?? '',
      email: j['email'] ?? '',
      phone: j['phone'],
      selectedColor: j['selectedColor'],
      size: j['size'],
      fabricType: j['fabricType'],
      sleeveStyle: j['sleeveStyle'],
      neckDesign: j['neckDesign'],
      customNotes: j['customNotes'],
      referenceImageURL: j['referenceImageURL'],
      measurements: Measurements.fromJson(j['measurements']),
      status: j['status'] ?? 'Pending',
      adminResponse: j['adminResponse'],
      dateSubmitted: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
      lastUpdated:   DateTime.tryParse(j['lastUpdated'] ?? '') ?? DateTime.now(),
    );
  }
}

class Inquiry {
  final String id;
  final String fullName, email, message;
  final String? phone;
  final bool isRead;
  final DateTime createdAt;

  Inquiry({required this.id, required this.fullName, required this.email,
    required this.message, this.phone, this.isRead = false,
    required this.createdAt});

  factory Inquiry.fromJson(Map<String, dynamic> j) => Inquiry(
    id:        j['_id'] ?? '',
    fullName:  j['fullName'] ?? '',
    email:     j['email'] ?? '',
    message:   j['message'] ?? '',
    phone:     j['phone'],
    isRead:    j['isRead'] ?? false,
    createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
  );
}
