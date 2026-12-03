import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/notifiers/login_notifiers.dart';
import 'package:pos_app/notifiers/order_notifiers.dart';
import 'package:pos_app/models/product.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pos_app/Screens/barcode_scanner_screen.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key});

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isSyncing = false;

  Future<void> _syncProducts() async {
    if (_isSyncing) return;

    final businessId = ref.read(loginNotifierProvider).value?.business_id;
    if (businessId == null || businessId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business ID is not available.')),
      );
      return;
    }

    setState(() => _isSyncing = true);
    final succeeded = await ref
        .read(productNotifierProvider.notifier)
        .syncProducts(businessId);
    if (!mounted) return;

    setState(() => _isSyncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          succeeded ? 'Products synced successfully.' : 'Product sync failed.',
        ),
      ),
    );
  }

  // Select an image from the gallery.
  Future<void> _pickAndUploadImage(int productId) async {
    final businessId = ref.read(loginNotifierProvider).value?.business_id;

    if (businessId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business ID is not available.')),
      );
      return;
    }

    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null || !mounted) return;

    try {
      await ref
          .read(productNotifierProvider.notifier)
          .uploadProductImage(
            productId: productId,
            businessId: businessId,
            image: image,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product image uploaded successfully.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  // Delete the existing product image.
  Future<void> _deleteProductImage(int productId) async {
    final businessId = ref.read(loginNotifierProvider).value?.business_id;

    if (businessId == null) return;

    try {
      await ref
          .read(productNotifierProvider.notifier)
          .deleteProductImage(productId: productId, businessId: businessId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product image deleted successfully.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Deletion failed: $e')));
    }
  }

  // Your existing create-product dialog.
  void _showCreateProductDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final costController = TextEditingController();
    final categoryController = TextEditingController();
    final skuController = TextEditingController();
    final quantityController = TextEditingController();
    final reorderController = TextEditingController();
    final descriptionController = TextEditingController();

    Future<void> scanBarcode() async {
      final barcode = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
      );

      if (barcode != null) {
        skuController.text = barcode;
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Product name'),
              ),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Unit price'),
              ),
              TextField(
                controller: costController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Cost price'),
              ),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(labelText: 'Category ID'),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: skuController,
                      decoration: const InputDecoration(
                        labelText: 'SKU / Barcode',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Scan barcode',
                    onPressed: scanBarcode,
                    icon: const Icon(Icons.qr_code_scanner),
                  ),
                ],
              ),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantity'),
              ),
              TextField(
                controller: reorderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Reorder level'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final businessId = ref
                  .read(loginNotifierProvider)
                  .value
                  ?.business_id;

              if (businessId == null || businessId == 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Business ID is not available.'),
                  ),
                );
                return;
              }

              try {
                await ref
                    .read(productNotifierProvider.notifier)
                    .createProduct(
                      businessId,
                      ProductRequest(
                        product_name: nameController.text,
                        unit_price:
                            double.tryParse(priceController.text) ?? 0.0,
                        category: int.tryParse(categoryController.text) ?? 0,
                        cost_price: costController.text,
                        sku: skuController.text,
                        quantity: int.tryParse(quantityController.text) ?? 0,
                        reorder_level:
                            int.tryParse(reorderController.text) ?? 0,
                        description: descriptionController.text,
                      ),
                    );

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Creation failed: $e')));
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final businessId = ref.read(loginNotifierProvider).value?.business_id;

      if (businessId != null) {
        ref.read(productNotifierProvider.notifier).fetchProducts(businessId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Sync products',
            onPressed: _isSyncing ? null : _syncProducts,
            icon: _isSyncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
          ),
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.only(top: 18, left: 18, right: 18),
        child: Column(
          children: [
            SearchBar(
              hintText: 'Search products...',
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {},
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                const Text('Product List', style: TextStyle(fontSize: 18)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _showCreateProductDialog,
                ),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () {},
                ),
              ],
            ),

            const SizedBox(height: 12),

            Expanded(
              child: productState.when(
                data: (products) {
                  if (products == null || products.isEmpty) {
                    return const Center(child: Text('No products available.'));
                  }

                  return GridView.builder(
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.85,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (context, index) {
                      final product = products[index];

                      final hasImage =
                          product.image_url != null &&
                          product.image_url!.isNotEmpty;

                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // PRODUCT IMAGE
                            Expanded(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  hasImage
                                      ? Image.network(
                                          product.image_url!,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return const Center(
                                                  child: Icon(
                                                    Icons.inventory_2,
                                                    size: 45,
                                                  ),
                                                );
                                              },
                                        )
                                      : const Center(
                                          child: Icon(
                                            Icons.inventory_2,
                                            size: 45,
                                          ),
                                        ),

                                  // UPLOAD / REPLACE
                                  Positioned(
                                    right: 5,
                                    top: 5,
                                    child: IconButton(
                                      tooltip: 'Upload or replace image',
                                      style: IconButton.styleFrom(
                                        backgroundColor: Colors.white,
                                      ),
                                      onPressed: () =>
                                          _pickAndUploadImage(product.id),
                                      icon: const Icon(
                                        Icons.add_a_photo,
                                        size: 19,
                                      ),
                                    ),
                                  ),

                                  // DELETE IMAGE
                                  if (hasImage)
                                    Positioned(
                                      left: 5,
                                      top: 5,
                                      child: IconButton(
                                        tooltip: 'Delete image',
                                        style: IconButton.styleFrom(
                                          backgroundColor: Colors.white,
                                        ),
                                        onPressed: () =>
                                            _deleteProductImage(product.id),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                          size: 19,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // PRODUCT DETAILS
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rs. ${product.unit_price.toStringAsFixed(2)}',
                                  ),
                                  Text(
                                    'Stock: ${product.quantity}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) =>
                    Center(child: Text('Error: $error')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
