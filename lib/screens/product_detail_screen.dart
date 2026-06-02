import 'package:flutter/material.dart';
import '../src/models/product_model.dart';
// ...existing code...
import '../src/image_helper.dart';
import '../src/api_repository.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({Key? key}) : super(key: key);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  ProductModel? productData;
  int quantity = 1;
  String selectedUnit = "";
  int _currentImageIndex = 0;
  bool loading = true;
  int? _cartId;

  @override
  void initState() {
    super.initState();
    // product data will be provided via Navigator arguments
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (productData == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is ProductModel) {
        productData = args;
        selectedUnit = productData?.unit ?? "250 g";
      }
      loading = false;
    }
  }

  Future<void> _changeQuantity(int delta) async {
    if (productData == null) return;
    final repo = ApiRepository();
    final newQty = (quantity + delta) < 1 ? 1 : (quantity + delta);
    if (_cartId != null) {
      final ok = await repo.updateCart(cartId: _cartId!, quantity: newQty, price: productData!.price * newQty);
      if (!mounted) return;
      if (ok) {
        setState(() => quantity = newQty);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update cart')));
      }
    } else {
      final cid = await repo.addToCart(userId: 1, productId: productData!.id, quantity: newQty, price: productData!.price * newQty);
      if (!mounted) return;
      if (cid != null) {
        setState(() {
          _cartId = cid;
          quantity = newQty;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add to cart')));
      }
    }
  }

  List<String> get images {
    if (productData == null) return [];
    return [productData!.image].whereType<String>().toList();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return Scaffold(body: Center(child: CircularProgressIndicator()));

  final title = productData?.name ?? "Product";
  final price = productData?.price ?? 0;
  final mrp = productData?.mrp ?? 0;
  final discount = productData?.discount ?? 0;
  final description = "";
  final isAvailable = productData?.isAvailable ?? true;
  final stockQty = 9999;
  final reviews = <dynamic>[];
  final averageRating = productData?.rating ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF7B1E1E),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              if (productData != null) Navigator.pushNamed(context, '/update_product', arguments: productData);
            },
          )
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 70),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image slider with rating overlay
                SizedBox(
                  height: 300,
                  child: Stack(
                    children: [
                      PageView.builder(
                        itemCount: images.length,
                        onPageChanged: (i) => setState(() => _currentImageIndex = i),
                        itemBuilder: (_, i) => widgetForImagePath(images[i], fit: BoxFit.contain),
                      ),
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(averageRating.toString(),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (images.length > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      images.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
                        width: _currentImageIndex == i ? 10 : 8,
                        height: _currentImageIndex == i ? 10 : 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentImageIndex == i ? Colors.red : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text('₹$price', style: const TextStyle(fontSize: 20, color: Color(0xFF7B1E1E))),
                          const SizedBox(width: 8),
                          if (discount > 0)
                            Text('₹$mrp', style: const TextStyle(fontSize: 16, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                          if (discount > 0) const SizedBox(width: 4),
                          if (discount > 0)
                            Text('$discount% off', style: const TextStyle(color: Colors.green)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(isAvailable ? "In Stock: $stockQty" : "Out of Stock",
                          style: TextStyle(color: isAvailable ? Colors.green : Colors.red)),
                      const SizedBox(height: 16),
                      // Quantity + Unit
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.grey),
                            ),
                            child: Row(
                              children: [
                                // Minus button
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), bottomLeft: Radius.circular(6)),
                                  ),
                                          child: IconButton(
                                            onPressed: quantity > 1
                                                ? () => _changeQuantity(-1)
                                                : null,
                                            icon: const Icon(Icons.remove, size: 18),
                                          ),
                                ),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Text('$quantity',
                                      key: ValueKey<int>(quantity),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      textAlign: TextAlign.center),
                                ),
                                // Plus button
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: const BorderRadius.only(topRight: Radius.circular(6), bottomRight: Radius.circular(6)),
                                  ),
                                  child: IconButton(
                                      onPressed: stockQty > quantity ? () => _changeQuantity(1) : null,
                                      icon: const Icon(Icons.add, size: 18),
                                    ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          DropdownButton<String>(
                            value: selectedUnit,
                            items: <String>[productData?.unit ?? "250 g", "500 g", "1 kg"]
                                .map((e) => DropdownMenuItem(child: Text(e), value: e))
                                .toList(),
                            onChanged: (v) => setState(() => selectedUnit = v!),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(description),
                      const SizedBox(height: 16),
                      // Highlights are not provided by ProductModel. Add custom content here if needed.
                      const SizedBox(height: 16),
                      if (reviews.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Reviews', style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ...reviews.map<Widget>((r) => Card(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  child: ListTile(
                                    title: Text(r['title'] ?? ""),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: List.generate(
                                            5,
                                            (i) => Icon(
                                              i < (r['rating'] ?? 0) ? Icons.star : Icons.star_border,
                                              size: 16,
                                              color: Colors.amber,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(r['comment'] ?? ""),
                                        const SizedBox(height: 2),
                                        Text(r['date'] ?? "", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      ],
                                    ),
                                  ),
                                )),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Admin: cart actions removed; product update available via AppBar edit button
        ],
      ),
    );
  }
}
