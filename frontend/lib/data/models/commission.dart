enum CommissionStatus {
  newRequest('new', 'New'),
  inProgress('in_progress', 'In progress'),
  completed('completed', 'Completed');

  const CommissionStatus(this.value, this.label);
  final String value;
  final String label;

  static CommissionStatus fromValue(String? v) => CommissionStatus.values
      .firstWhere((s) => s.value == v, orElse: () => CommissionStatus.newRequest);
}

class Commission {
  const Commission({
    required this.id,
    required this.name,
    required this.size,
    required this.medium,
    required this.budgetRange,
    required this.description,
    required this.status,
    required this.createdAt,
    this.email,
    this.whatsapp,
    this.referenceImageUrl,
  });

  final String id;
  final String name;
  final String? email;
  final String? whatsapp;
  final String size;
  final String medium;
  final String budgetRange;
  final String description;
  final String? referenceImageUrl;
  final CommissionStatus status;
  final DateTime createdAt;

  factory Commission.fromJson(Map<String, dynamic> json) => Commission(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        email: json['email'] as String?,
        whatsapp: json['whatsapp'] as String?,
        size: json['size'] as String? ?? '',
        medium: json['medium'] as String? ?? '',
        budgetRange: json['budget_range'] as String? ?? '',
        description: json['description'] as String? ?? '',
        referenceImageUrl: json['reference_image_url'] as String?,
        status: CommissionStatus.fromValue(json['status'] as String?),
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      );
}

/// What the commission form sends to POST /api/commissions.
class CommissionRequest {
  const CommissionRequest({
    required this.name,
    required this.size,
    required this.medium,
    required this.budgetRange,
    required this.description,
    this.email,
    this.whatsapp,
    this.referenceImageUrl,
  });

  final String name;
  final String? email;
  final String? whatsapp;
  final String size;
  final String medium;
  final String budgetRange;
  final String description;
  final String? referenceImageUrl;

  Map<String, dynamic> toJson() => {
        'name': name,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (whatsapp != null && whatsapp!.isNotEmpty) 'whatsapp': whatsapp,
        'size': size,
        'medium': medium,
        'budget_range': budgetRange,
        'description': description,
        if (referenceImageUrl != null) 'reference_image_url': referenceImageUrl,
      };
}
