enum PaintingCategory {
  oil('oil', 'Oil'),
  acrylic('acrylic', 'Acrylic'),
  watercolor('watercolor', 'Watercolor'),
  mixedMedia('mixed_media', 'Mixed media');

  const PaintingCategory(this.value, this.label);
  final String value;
  final String label;

  static PaintingCategory fromValue(String? v) =>
      PaintingCategory.values.firstWhere((c) => c.value == v, orElse: () => PaintingCategory.oil);
}

enum PaintingStatus {
  available('available', 'Available'),
  sold('sold', 'Sold');

  const PaintingStatus(this.value, this.label);
  final String value;
  final String label;

  static PaintingStatus fromValue(String? v) =>
      v == 'sold' ? PaintingStatus.sold : PaintingStatus.available;
}

class Painting {
  const Painting({
    required this.id,
    required this.title,
    required this.category,
    required this.dimensions,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.status,
    this.year,
    this.createdAt,
  });

  final String id;
  final String title;
  final PaintingCategory category;
  final String dimensions;
  final int price;
  final String imageUrl;
  final String description;
  final PaintingStatus status;
  final int? year;
  final DateTime? createdAt;

  bool get isSold => status == PaintingStatus.sold;
  bool get isAvailable => status == PaintingStatus.available;

  factory Painting.fromJson(Map<String, dynamic> json) => Painting(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        category: PaintingCategory.fromValue(json['category'] as String?),
        dimensions: json['dimensions'] as String? ?? '',
        price: (json['price'] as num? ?? 0).toInt(),
        imageUrl: json['image_url'] as String? ?? '',
        description: json['description'] as String? ?? '',
        status: PaintingStatus.fromValue(json['status'] as String?),
        year: (json['year'] as num?)?.toInt(),
        createdAt: json['created_at'] == null ? null : DateTime.tryParse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.value,
        'dimensions': dimensions,
        'price': price,
        'image_url': imageUrl,
        'description': description,
        'status': status.value,
        'year': year,
        'created_at': createdAt?.toIso8601String(),
      };

  /// Body for create/update requests (no id or timestamps).
  Map<String, dynamic> toRequest() => {
        'title': title,
        'category': category.value,
        'dimensions': dimensions,
        'price': price,
        'image_url': imageUrl,
        'description': description,
        'status': status.value,
        'year': year,
      };

  Painting copyWith({PaintingStatus? status}) => Painting(
        id: id,
        title: title,
        category: category,
        dimensions: dimensions,
        price: price,
        imageUrl: imageUrl,
        description: description,
        status: status ?? this.status,
        year: year,
        createdAt: createdAt,
      );
}
