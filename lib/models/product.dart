class ProductResponse {
  final int id;
  final String name;
  final int? category;
  final double unitPrice;
  final String? costPrice;
  final String? sku;
  final int businessId;
  final int quantity;
  final int reorderLevel;
  final bool isLowStock;
  final String? description;
  final String? imageUrl;
  final String? imagePublicId;
  final DateTime isCreatedAt;
  final DateTime isUpdatedAt;

  static double _toDouble(dynamic value) {
    if (value is int) {
      return value.toDouble();
    } else if (value is double) {
      return value;
    } else if (value is String) {
      return double.tryParse(value) ?? 0.0;
    } else {
      return 0.0;
    }
  }

  static String? _toNullableString(dynamic value) {
    return value?.toString();
  }

  ProductResponse({
    required this.id,
    required this.name,
    required this.category,
    required this.unitPrice,
    required this.costPrice,
    required this.sku,
    required this.businessId,
    required this.quantity,
    required this.reorderLevel,
    required this.isLowStock,
    required this.description,
    required this.imageUrl,
    required this.imagePublicId,
    required this.isCreatedAt,
    required this.isUpdatedAt,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'] is Map
        ? Map<String, dynamic>.from(json['product'] as Map)
        : json;

    return ProductResponse(
      id: productJson['id'] as int,
      name: productJson['product_name'] as String,
      category: productJson['category'] as int?,
      unitPrice: _toDouble(productJson['unit_price']),
      costPrice: _toNullableString(productJson['cost_price']),
      sku: _toNullableString(productJson['sku']),
      businessId: productJson['business_id'] as int,
      quantity: productJson['quantity'] as int,
      reorderLevel: productJson['reorder_level'] as int,
      isLowStock: productJson['is_low_stock'] as bool,
      description: _toNullableString(productJson['description']),
      imageUrl: _toNullableString(productJson['image_url']),
      imagePublicId: _toNullableString(productJson['image_public_id']),
      isCreatedAt: DateTime.parse(productJson['is_created_at'] as String),
      isUpdatedAt: DateTime.parse(productJson['is_updated_at'] as String),
    );
  }
}

class ProductRequest {
  final String productName;
  final int category;
  final double unitPrice;
  final String? costPrice;
  final String? sku;
  final int quantity;
  final int? reorderLevel;
  final String? description;

  ProductRequest({
    required this.productName,
    required this.category,
    required this.unitPrice,
    this.costPrice,
    this.sku,
    required this.quantity,
    this.reorderLevel,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'product_name': productName,
      'category': category,
      'unit_price': unitPrice,
      'cost_price': costPrice,
      'sku': sku,
      'quantity': quantity,
      'reorder_level': reorderLevel,
      'description': description,
    };
  }
}

class ProductImageResponse {
  final String message;
  final String imageUrl;
  final String imagePublicId;

  ProductImageResponse({
    required this.message,
    required this.imageUrl,
    required this.imagePublicId,
  });

  factory ProductImageResponse.fromJson(Map<String, dynamic> json) {
    return ProductImageResponse(
      message: json['message'] as String,
      imageUrl: json['image_url'] as String,
      imagePublicId: json['image_public_id'] as String,
    );
  }
}
