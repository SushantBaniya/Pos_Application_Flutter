import 'package:drift/drift.dart';

import 'package:pos_app/core/databases/app_database.dart';
import 'package:pos_app/core/databases/product_DAO.dart';
import 'package:pos_app/models/product.dart';
import 'package:pos_app/services/retrofit_all.dart';

class ProductRepository {
  final ProductApi remote;
  final ProductDao local;

  ProductRepository({required this.remote, required this.local});

  // READ LOCAL PRODUCTS
  Stream<List<Product>> watchProducts(int businessId) {
    return local.watchProducts(businessId);
  }

  // FETCH FROM DJANGO AND SAVE TO SQLITE
  Future<List<ProductResponse>> refreshProducts(int businessId) async {
    final remoteProducts = await remote.getProducts(businessId);

    final localProducts = remoteProducts.map((product) {
      return ProductsCompanion.insert(
        serverId: Value(product.id),
        name: product.name,
        category: Value(product.category),
        unitPrice: product.unit_price,
        costPrice: Value(product.cost_price),
        sku: Value(product.sku),
        businessId: product.business_id,
        quantity: product.quantity,
        reorderLevel: product.reorder_level,
        isLowStock: product.is_low_stock,
        description: Value(product.description),
        imageUrl: Value(product.image_url as String?),
        imagePublicId: Value(product.image_public_id),
        createdAt: product.is_created_at,
        updatedAt: product.is_updated_at,
        isSynced: const Value(true),
      );
    }).toList();

    await local.upsertProducts(localProducts);
    await local.deleteMissingServerProducts(
      businessId,
      remoteProducts.map((product) => product.id).toSet(),
    );
    return remoteProducts;
  }
}
