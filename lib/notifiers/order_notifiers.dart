import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/models/order.dart';
import 'package:pos_app/notifiers/providers.dart';
import 'package:pos_app/services/retrofit_all.dart';
import 'package:pos_app/models/product.dart';
import 'package:pos_app/models/counter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pos_app/notifiers/database_provider.dart';
import 'package:pos_app/core/databases/app_database.dart';

class OrderNotifier extends AsyncNotifier<OrderResponse?> {
  @override
  Future<OrderResponse?> build() async {
    return null;
  }

  Future<void> createOrder(OrderRequest orderRequest, int businessId) async {
    state = const AsyncValue.loading();
    try {
      final orderApi = ref.read(orderApiProvider);
      final response = await orderApi.createOrder(businessId, orderRequest);
      state = AsyncValue.data(response);
    } on SocketException catch (e) {
      state = AsyncValue.error(
        'No Internet connection: ${e.message}',
        StackTrace.current,
      );
    } catch (e) {
      state = AsyncValue.error(
        'Order creation failed: ${e.toString()}',
        StackTrace.current,
      );
    }
  }
}

final orderNotifierProvider =
    AsyncNotifierProvider<OrderNotifier, OrderResponse?>(() => OrderNotifier());

final orderApiProvider = Provider<OrderListApi>((ref) {
  final dio = ref.read(dioClientProvider);
  return OrderListApi(dio);
});

final productApiProvider = Provider<ProductApi>((ref) {
  final dio = ref.read(dioClientProvider);
  return ProductApi(dio);
});

class ProductNotifier extends AsyncNotifier<List<ProductResponse>?> {
  @override
  Future<List<ProductResponse>?> build() async {
    return null;
  }

  Future<void> fetchProducts(int businessId) async {
    final repository = ref.read(productRepositoryProvider);
    var hasCachedProducts = false;

    // Show the cached catalog immediately, including when the API is offline.
    try {
      final cachedProducts = await repository.watchProducts(businessId).first;
      state = AsyncValue.data(cachedProducts.map(_toProductResponse).toList());
      hasCachedProducts = true;
    } catch (_) {
      state = const AsyncValue.data(<ProductResponse>[]);
    }

    try {
      final response = await repository.refreshProducts(businessId);
      state = AsyncValue.data(response);
    } catch (e) {
      // Keep cached products visible if refreshing the server fails.
      if (!hasCachedProducts) {
        state = AsyncValue.error(
          'Failed to fetch products: ${e.toString()}',
          StackTrace.current,
        );
      }
    }
  }

  Future<bool> syncProducts(int businessId) async {
    try {
      final response = await ref
          .read(productRepositoryProvider)
          .refreshProducts(businessId);
      state = AsyncValue.data(response);
      return true;
    } catch (_) {
      return false;
    }
  }

  ProductResponse _toProductResponse(Product product) => ProductResponse(
    id: product.serverId ?? product.id,
    name: product.name,
    category: product.category,
    unit_price: product.unitPrice,
    cost_price: product.costPrice,
    sku: product.sku,
    business_id: product.businessId,
    quantity: product.quantity,
    reorder_level: product.reorderLevel,
    is_low_stock: product.isLowStock,
    description: product.description,
    image_url: product.imageUrl,
    image_public_id: product.imagePublicId,
    is_created_at: product.createdAt,
    is_updated_at: product.updatedAt,
  );

  Future<void> createProduct(
    int businessId,
    ProductRequest productRequest,
  ) async {
    state = const AsyncValue.loading();
    try {
      final productApi = ref.read(productApiProvider);
      await productApi.createProduct(
        businessId,
        productRequest,
      );
      // After creating the product, you might want to fetch the updated list of products
      await fetchProducts(
        businessId,
      ); // Optionally, you can return the newly created product
    } on SocketException catch (e) {
      state = AsyncValue.error(
        'No Internet connection: ${e.message}',
        StackTrace.current,
      );
    } catch (e) {
      state = AsyncValue.error(
        'Failed to create product: ${e.toString()}',
        StackTrace.current,
      );
    }
  }

  Future<void> uploadProductImage({
    required int productId,
    required int businessId,
    required XFile image,
  }) async {
    try {
      final productApi = ref.read(productApiProvider);

      final multipartImage = await MultipartFile.fromFile(
        image.path,
        filename: image.name,
      );

      await productApi.uploadProductImage(productId, multipartImage);

      // Refresh products to get the updated image URL.
      await fetchProducts(businessId);
    } catch (e) {
      throw Exception('Failed to upload product image: $e');
    }
  }

  Future<void> deleteProductImage({
    required int productId,
    required int businessId,
  }) async {
    try {
      final productApi = ref.read(productApiProvider);

      await productApi.deleteProductImage(productId);

      // Refresh products after deletion.
      await fetchProducts(businessId);
    } catch (e) {
      throw Exception('Failed to delete product image: $e');
    }
  }
}

final productNotifierProvider =
    AsyncNotifierProvider<ProductNotifier, List<ProductResponse>?>(
      () => ProductNotifier(),
    );

class CounterNotifier extends AsyncNotifier<List<CounterResponse>?> {
  @override
  Future<List<CounterResponse>?> build() async {
    return null;
  }

  Future<void> fetchCounters(int businessId) async {
    state = const AsyncValue.loading();
    try {
      final counterApi = ref.read(counterApiProvider);
      final response = await counterApi.getCounters(businessId);
      state = AsyncValue.data(response);
    } on SocketException catch (e) {
      state = AsyncValue.error(
        'No Internet connection: ${e.message}',
        StackTrace.current,
      );
    } catch (e) {
      state = AsyncValue.error(
        'Failed to fetch counters: ${e.toString()}',
        StackTrace.current,
      );
    }
  }

  Future<void> createCounter(
    CounterRequest counterRequest,
    int businessId,
  ) async {
    state = const AsyncValue.loading();
    try {
      final counterApi = ref.read(counterApiProvider);
      await counterApi.createCounter(businessId, counterRequest);
      // After creating the counter, you might want to fetch the updated list of counters
      await fetchCounters(
        businessId,
      ); // Optionally, you can return the newly created counter
    } on SocketException catch (e) {
      state = AsyncValue.error(
        'No Internet connection: ${e.message}',
        StackTrace.current,
      );
    } catch (e) {
      state = AsyncValue.error(
        'Failed to create counter: ${e.toString()}',
        StackTrace.current,
      );
    }
  }
}

final counterApiProvider = Provider<CounterApi>((ref) {
  final dio = ref.read(dioClientProvider);
  return CounterApi(dio);
});

final counterNotifierProvider =
    AsyncNotifierProvider<CounterNotifier, List<CounterResponse>?>(
      () => CounterNotifier(),
    );

class CartNotifier extends Notifier<Map<int, int>> {
  @override
  Map<int, int> build() => {};

  void addProduct(ProductResponse product) {
    state = {...state, product.id: (state[product.id] ?? 0) + 1};
  }

  void removeProduct(ProductResponse product) {
    final quantity = state[product.id] ?? 0;

    if (quantity <= 1) {
      final updated = {...state}..remove(product.id);
      state = updated;
    } else {
      state = {...state, product.id: quantity - 1};
    }
  }

  void clearCart() {
    state = {};
  }

  List<Item> toOrderItems() {
    return state.entries
        .map((entry) => Item(product_id: entry.key, quantity: entry.value))
        .toList();
  }
}

final cartNotifierProvider = NotifierProvider<CartNotifier, Map<int, int>>(
  CartNotifier.new,
);

class FetchOrderNotifier extends AsyncNotifier<List<Order>?> {
  @override
  Future<List<Order>?> build() async {
    return null;
  }

  Future<void> fetchOrders(int businessId, int counterId) async {
    state = const AsyncValue.loading();
    try {
      final orderApi = ref.read(orderApiProvider);
      final response = await orderApi.getOrdersByCounter(businessId, counterId);
      state = AsyncValue.data(response);
    } on SocketException catch (e) {
      state = AsyncValue.error(
        'No Internet connection: ${e.message}',
        StackTrace.current,
      );
    } catch (e) {
      state = AsyncValue.error(
        'Failed to fetch orders: ${e.toString()}',
        StackTrace.current,
      );
    }
  }
}

final fetchOrderNotifierProvider =
    AsyncNotifierProvider<FetchOrderNotifier, List<Order>?>(
      () => FetchOrderNotifier(),
    );
