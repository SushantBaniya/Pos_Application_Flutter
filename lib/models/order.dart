class OrderRequest {
  final int? customerId;
  final int? counterId;
  final double totalAmount;
  final double tax;
  final double discount;
  final List<Item> items;

  OrderRequest({
    this.customerId,
    this.counterId,
    required this.totalAmount,
    required this.tax,
    required this.discount,
    required this.items,
  }) : assert(
         (customerId != null) ^ (counterId != null),
         'Exactly one of customerId or counterId must be provided',
       );

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'counter_id': counterId,
      'total_amount': totalAmount,
      'tax': tax,
      'discount': discount,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class Item {
  final int productId;
  final int quantity;

  Item({required this.productId, required this.quantity});

  Map<String, dynamic> toJson() {
    return {'product_id': productId, 'quantity': quantity};
  }
}

class OrderResponse {
  final String message;
  final Order order;
  final int? counterId;
  final int itemsCreated;

  OrderResponse({
    required this.message,
    required this.order,
    required this.counterId,
    required this.itemsCreated,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      message: json['message'] as String,
      order: Order.fromJson(json['order'] as Map<String, dynamic>),
      counterId: json['counter_id'] as int?,
      itemsCreated: json['items_created'] as int,
    );
  }
}

class Order {
  final int id;
  final int businessId;
  final String businessName;
  final int? customerId;
  final String? customerName;
  final DateTime orderDate;
  final DateTime updatedAt;
  final DateTime createdAt;
  final double totalAmount;
  final String? status;
  final int? counterId;
  final String? counterNumber;
  final List<Items> items;

  Order({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.customerId,
    required this.customerName,
    required this.orderDate,
    required this.updatedAt,
    required this.createdAt,
    required this.totalAmount,
    this.status,
    required this.counterId,
    required this.counterNumber,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as int,
      businessId: json['business_id'] as int,
      businessName: json['business_name'] as String,
      customerId: json['customer_id'] as int?,
      customerName: json['customer_name'] as String?,
      orderDate: DateTime.parse(json['order_date'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      totalAmount: _toDouble(json['total_amount']),
      status: json['status'] as String?,
      counterId: json['counter_id'] as int?,
      counterNumber: json['counter_number']?.toString(),
      items: (json['items'] as List<dynamic>)
          .map((item) => Items.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Items {
  final int id;
  final int order;
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? status;

  Items({
    required this.id,
    required this.order,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.status,
  });

  factory Items.fromJson(Map<String, dynamic> json) {
    return Items(
      id: json['id'] as int,
      order: (json['order'] ?? json['order_id']) as int,
      productId: json['product_id'] as int,
      productName: json['product_name'] as String,
      quantity: json['quantity'] as int,
      unitPrice: _toDouble(json['unit_price']),
      totalPrice: _toDouble(json['total_price']),
      status: json['status'] as String?,
    );
  }
}

double _toDouble(dynamic value) {
  return value is num ? value.toDouble() : double.parse(value as String);
}

class OrderTarget {
  final int? customerId;
  final int? counterId;

  const OrderTarget({this.customerId, this.counterId})
    : assert(
        (customerId != null) ^ (counterId != null),
        'Choose either customer or counter',
      );
}
