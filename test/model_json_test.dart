import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/models/counter.dart';
import 'package:pos_app/models/order.dart';
import 'package:pos_app/models/product.dart';
import 'package:pos_app/models/signup.dart';

void main() {
  test(
    'product response maps snake_case API fields to camelCase properties',
    () {
      final product = ProductResponse.fromJson({
        'id': 12,
        'product_name': 'Tea',
        'category': 4,
        'unit_price': 2.5,
        'cost_price': '1.25',
        'sku': 'tea-12',
        'business_id': 7,
        'quantity': 20,
        'reorder_level': 3,
        'is_low_stock': false,
        'description': 'Black tea',
        'image_url': 'https://example.test/tea.png',
        'image_public_id': 'products/tea',
        'is_created_at': '2025-01-02T03:04:05Z',
        'is_updated_at': '2025-01-03T03:04:05Z',
      });

      expect(product.name, 'Tea');
      expect(product.unitPrice, 2.5);
      expect(product.businessId, 7);
      expect(product.reorderLevel, 3);
      expect(product.isLowStock, isFalse);
      expect(product.imageUrl, 'https://example.test/tea.png');
      expect(product.imagePublicId, 'products/tea');
    },
  );

  test('requests retain backend snake_case JSON keys', () {
    expect(
      ProductRequest(
        productName: 'Tea',
        category: 4,
        unitPrice: 2.5,
        costPrice: '1.25',
        sku: 'tea-12',
        quantity: 20,
        reorderLevel: 3,
        description: 'Black tea',
      ).toJson(),
      {
        'product_name': 'Tea',
        'category': 4,
        'unit_price': 2.5,
        'cost_price': '1.25',
        'sku': 'tea-12',
        'quantity': 20,
        'reorder_level': 3,
        'description': 'Black tea',
      },
    );
    expect(
      OrderRequest(
        customerId: 5,
        totalAmount: 50,
        tax: 2,
        discount: 1,
        items: [Item(productId: 12, quantity: 2)],
      ).toJson(),
      {
        'customer_id': 5,
        'counter_id': null,
        'total_amount': 50,
        'tax': 2,
        'discount': 1,
        'items': [
          {'product_id': 12, 'quantity': 2},
        ],
      },
    );
    expect(CounterRequest(counterNumber: 3, location: 'Front').toJson(), {
      'counter_number': 3,
      'location': 'Front',
    });
    expect(
      SignupRequest(phoneNumber: '5550100', businessName: 'Shop').toJson(),
      {
        'username': null,
        'email': null,
        'password': null,
        'phone_number': '5550100',
        'business_name': 'Shop',
      },
    );
  });
}
