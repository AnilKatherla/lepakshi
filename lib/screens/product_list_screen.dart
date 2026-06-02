import 'package:flutter/material.dart';

import '../src/api_repository.dart';
import '../src/models/product_model.dart';
import '../src/models/category_model.dart';
import '../src/image_helper.dart';

class ProductListScreen extends StatefulWidget {
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ApiRepository repo = ApiRepository();

  List<ProductModel> _allProducts = [];
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];

  // Admin app: cart functionality removed from product list

  bool _loading = true;
  int _selectedCategoryId = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
  final products = await repo.fetchProductsByCategory(0);
  final categories = await repo.fetchCategories();

    setState(() {
      _allProducts = products;
      _categories = categories;
      _products = products;
      _loading = false;
    });
  }

  void _applyFilters() {
    List<ProductModel> filtered = _allProducts;

    if (_selectedCategoryId != 0) {
      filtered =
          filtered.where((p) => p.categoryId == _selectedCategoryId).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered =
          filtered.where((p) => p.name.toLowerCase().contains(q)).toList();
    }

    setState(() => _products = filtered);
  }

  // cart totals removed in admin app

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF7B1E1E),
        title: const Text('Products'),
        actions: [],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                /// 🔍 SEARCH
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: TextField(
                    onChanged: (v) {
                      _searchQuery = v;
                      _applyFilters();
                    },
                    decoration: InputDecoration(
                      hintText: 'Search products…',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: Row(
                    children: [
                      /// 📂 CATEGORIES
                      Container(
                        width: 100,
                        color: const Color(0xFFFFF0F0),
                        child: ListView.builder(
                          itemCount: _categories.length,
                          itemBuilder: (_, i) {
                            final c = _categories[i];
                            final selected =
                                c.id == _selectedCategoryId;

                            return InkWell(
                              onTap: () {
                                setState(() =>
                                    _selectedCategoryId = c.id);
                                _applyFilters();
                              },
                              child: Container(
                                margin: const EdgeInsets.all(6),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFF7B1E1E)
                                      : Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.white,
                                      child: widgetForImagePath(
                                        c.image,
                                        width: 30,
                                        height: 30,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      c.name,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: selected
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      /// 🛍 PRODUCTS
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.68,
                          ),
                          itemCount: _products.length,
                          itemBuilder: (_, i) {
                            final p = _products[i];

                            return _ProductCard(
                              product: p,
                              onUpdate: () => Navigator.pushNamed(context, '/update_product', arguments: p),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      // Admin app: bottom navigation removed
    );
  }
}

/// 🧱 PRODUCT CARD
class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onUpdate;

  const _ProductCard({
    required this.product,
    this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, '/product_detail', arguments: product);
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: widgetForImagePath(product.image, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(product.unit, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text('₹${product.price}', style: const TextStyle(color: Color(0xFF7B1E1E), fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            if (onUpdate != null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(onPressed: onUpdate, child: const Text('Update')),
              )
          ],
        ),
      ),
    );
  }
}
