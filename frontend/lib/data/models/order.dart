enum PaymentMethod {
  cod('cod', 'Cash on Delivery'),
  upi('upi', 'UPI'),
  razorpay('razorpay', 'Card / Netbanking (Razorpay)');

  const PaymentMethod(this.value, this.label);
  final String value;
  final String label;

  static PaymentMethod fromValue(String? v) =>
      PaymentMethod.values.firstWhere((m) => m.value == v, orElse: () => PaymentMethod.cod);
}

enum OrderStatus {
  pending('pending', 'Pending'),
  shipped('shipped', 'Shipped'),
  delivered('delivered', 'Delivered'),
  cancelled('cancelled', 'Cancelled');

  const OrderStatus(this.value, this.label);
  final String value;
  final String label;

  static OrderStatus fromValue(String? v) =>
      OrderStatus.values.firstWhere((s) => s.value == v, orElse: () => OrderStatus.pending);
}

class ShippingAddress {
  const ShippingAddress({
    required this.line1,
    this.line2,
    required this.city,
    required this.state,
    required this.pincode,
    this.country = 'India',
  });

  final String line1;
  final String? line2;
  final String city;
  final String state;
  final String pincode;
  final String country;

  factory ShippingAddress.fromJson(Map<String, dynamic> json) => ShippingAddress(
        line1: json['line1'] as String? ?? '',
        line2: json['line2'] as String?,
        city: json['city'] as String? ?? '',
        state: json['state'] as String? ?? '',
        pincode: json['pincode'] as String? ?? '',
        country: json['country'] as String? ?? 'India',
      );

  Map<String, dynamic> toJson() => {
        'line1': line1,
        if (line2 != null && line2!.isNotEmpty) 'line2': line2,
        'city': city,
        'state': state,
        'pincode': pincode,
        'country': country,
      };

  String get multiline => [
        line1,
        if (line2 != null && line2!.isNotEmpty) line2!,
        '$city, $state $pincode',
        country,
      ].join('\n');
}

class OrderItem {
  const OrderItem({
    required this.paintingId,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.dimensions,
  });

  final String paintingId;
  final String title;
  final int price;
  final String imageUrl;
  final String dimensions;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        paintingId: json['painting_id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        price: (json['price'] as num? ?? 0).toInt(),
        imageUrl: json['image_url'] as String? ?? '',
        dimensions: json['dimensions'] as String? ?? '',
      );
}

class Order {
  const Order({
    required this.id,
    required this.buyerName,
    required this.phone,
    required this.email,
    required this.address,
    required this.items,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    required this.createdAt,
    this.paymentReference,
    this.notes,
  });

  final String id;
  final String buyerName;
  final String phone;
  final String email;
  final ShippingAddress address;
  final List<OrderItem> items;
  final int total;
  final PaymentMethod paymentMethod;
  final String paymentStatus; // pending | paid
  final String? paymentReference;
  final String? notes;
  final OrderStatus status;
  final DateTime createdAt;

  bool get isPaid => paymentStatus == 'paid';

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        buyerName: json['buyer_name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        address: ShippingAddress.fromJson(
          (json['shipping_address'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
        items: ((json['items'] as List?) ?? const [])
            .map((e) => OrderItem.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        total: (json['total'] as num? ?? 0).toInt(),
        paymentMethod: PaymentMethod.fromValue(json['payment_method'] as String?),
        paymentStatus: json['payment_status'] as String? ?? 'pending',
        paymentReference: json['payment_reference'] as String?,
        notes: json['notes'] as String?,
        status: OrderStatus.fromValue(json['status'] as String?),
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      );
}

/// What the checkout form sends to POST /api/orders.
class OrderRequest {
  const OrderRequest({
    required this.buyerName,
    required this.phone,
    required this.email,
    required this.address,
    required this.paintingIds,
    required this.paymentMethod,
    this.paymentReference,
    this.notes,
  });

  final String buyerName;
  final String phone;
  final String email;
  final ShippingAddress address;
  final List<String> paintingIds;
  final PaymentMethod paymentMethod;
  final String? paymentReference;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'buyer_name': buyerName,
        'phone': phone,
        'email': email,
        'shipping_address': address.toJson(),
        'painting_ids': paintingIds,
        'payment_method': paymentMethod.value,
        if (paymentReference != null) 'payment_reference': paymentReference,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };
}
