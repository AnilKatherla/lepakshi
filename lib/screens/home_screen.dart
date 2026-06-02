import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../src/api_repository.dart';
import '../src/models/banner_model.dart';
import '../src/models/category_model.dart';
import '../src/models/product_model.dart';
import '../src/image_helper.dart';
// ...existing code...

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController =
      PageController(viewportFraction: 0.92);
  Timer? _bannerTimer;

  final ApiRepository repo = ApiRepository();

  List<BannerModel> banners = [];
  List<CategoryModel> categories = [];
  List<ProductModel> allProducts = [];
  List<ProductModel> products = [];
  String? _errorMessage;

  final Map<int, int> _cartQty = {};
  // cart ids not used in admin app

  bool _loading = true;
  bool _isGuest = true;
  int _currentBanner = 0;
  // tab index removed for admin app
  int _selectedCategoryId = 0;
  bool _isWholesale = false;

  @override
  void initState() {
    super.initState();
    _startBannerAutoSlide();
    _loadGuestState();
    _loadAssets();
  }

  Future<void> _loadGuestState() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    setState(() => _isGuest = token == null || token.isEmpty);
  }

  Future<void> _loadAssets() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      banners = await repo.fetchBanners();
      categories = await repo.fetchCategories();

      // Try to fetch all products first; some APIs may not support category_id=0.
      allProducts = await repo.fetchProductsByCategory(0);
      if (allProducts.isEmpty && categories.isNotEmpty) {
        // fallback: fetch products for the first category
        allProducts = await repo.fetchProductsByCategory(categories.first.id);
        _selectedCategoryId = categories.first.id;
      }
      products = allProducts;
    } catch (e) {
      _errorMessage = 'Failed to load data. Please check your network and retry.';
    } finally {
      setState(() => _loading = false);
    }
  }

  void _filterProducts(int categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      products = categoryId == 0
          ? allProducts
          : allProducts.where((p) => p.categoryId == categoryId).toList();
    });
  }

  void _startBannerAutoSlide() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_bannerController.hasClients && banners.isNotEmpty) {
        _currentBanner = (_currentBanner + 1) % banners.length;
        _bannerController.animateToPage(
          _currentBanner,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _runNetworkChecks() async {
    final endpoints = {
      'banners': 'https://ivadesigntech.com/lepakshi/api/Banners/bannerList',
      'categories': 'https://ivadesigntech.com/lepakshi/api/Categories/categoryList',
      'products': 'https://ivadesigntech.com/lepakshi/api/Products/productList?category_id=1',
    };
    final results = <String, String>{};
    for (final e in endpoints.entries) {
      try {
        final r = await http.get(Uri.parse(e.value)).timeout(const Duration(seconds: 8));
        results[e.key] = 'HTTP ${r.statusCode} — ${r.body.length} bytes';
      } catch (err) {
        results[e.key] = 'Error: $err';
      }
    }

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Network check results', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          for (final kv in results.entries)
            ListTile(title: Text(kv.key), subtitle: Text(kv.value)),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
        ]),
      ),
    );
  }

  // ---------------- SEARCH ----------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        onChanged: (v) {
          setState(() {
            products = allProducts
                .where((p) =>
                    p.name.toLowerCase().contains(v.toLowerCase()))
                .toList();
          });
        },
        onSubmitted: (v) => Navigator.pushNamed(
          context,
          '/product_list',
          arguments: {'search': v},
        ),
        decoration: InputDecoration(
          hintText: 'Search spices, dry fruits…',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ---------------- SECTION HEADER ----------------
  Widget _sectionHeader({
    required String title,
    required VoidCallback onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ElevatedButton(
            onPressed: onViewAll,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7B1E1E),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            ),
            child: const Text(
              'View All',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- HOME CONTENT ----------------
  Widget _homeContent() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadAssets, child: const Text('Retry'))
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _SearchBarDelegate(child: _buildSearchBar()),
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// BANNERS
              SizedBox(
                height: 170,
                child: PageView.builder(
                  controller: _bannerController,
                  itemCount: banners.length,
                  itemBuilder: (_, i) {
                    final b = banners[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Stack(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: widgetForImagePath(b.image, fit: BoxFit.cover),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.black54, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                            onPressed: () {
                              Navigator.pushNamed(context, '/update_banner', arguments: b);
                            },
                            child: const Text('Update', style: TextStyle(fontSize: 12)),
                          ),
                        )
                      ]),
                    );
                  },
                ),
              ),

              /// CATEGORIES
              _sectionHeader(
                title: 'Categories',
                onViewAll: () {
                  Navigator.pushNamed(context, '/product_list');
                },
              ),

              SizedBox(
                height: 110,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final c = categories[i];
                    return _CategoryCard(
                      imagePath: c.image,
                      label: c.name,
                      selected: _selectedCategoryId == c.id,
                      onTap: () => _filterProducts(c.id),
                      onUpdate: () => Navigator.pushNamed(context, '/update_category', arguments: c),
                    );
                  },
                ),
              ),

              /// PRODUCTS
              _sectionHeader(
                title: 'Products',
                onViewAll: () {
                  Navigator.pushNamed(
                    context,
                    '/product_list',
                    arguments: {'categoryId': _selectedCategoryId},
                  );
                },
              ),

              SizedBox(
                height: 280,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final p = products[i];
                    return _ProductCard(
                      product: p,
                      qty: 0,
                      onAdd: () {},
                      onRemove: () {},
                      onUpdate: () => Navigator.pushNamed(context, '/update_product', arguments: p),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalQty =
        _cartQty.values.fold<int>(0, (sum, v) => sum + v);

  return Scaffold(
      appBar: AppBar(
  backgroundColor: const Color(0xFF7B1E1E),
  titleSpacing: 16,
  title: const Text(
    'Lepakshi',
    style: TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 18,
      color: Colors.white,
    ),
  ),
  centerTitle: false,
  actions: [
    if (_isGuest)
      TextButton(
        onPressed: () => Navigator.pushNamed(context, '/login'),
        child: const Text(
          'LOGIN',
          style: TextStyle(color: Colors.white),
        ),
      ),
    IconButton(
      icon: const Icon(Icons.wifi_tethering),
      onPressed: _runNetworkChecks,
      tooltip: 'Run network checks',
    ),
    Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_cart),
          onPressed: () {
            Navigator.pushNamed(context, '/cart');
          },
        ),
        if (totalQty > 0)
          Positioned(
            right: 6,
            top: 6,
            child: CircleAvatar(
              radius: 9,
              backgroundColor: Colors.red,
              child: Text(
                '$totalQty',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    ),
  ],
  flexibleSpace: SafeArea(
    child: Center(
        child: Container(
        height: 30,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Color.fromRGBO(255, 255, 255, 0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ToggleButtons(
          isSelected: [_isWholesale == false, _isWholesale == true],
          onPressed: (index) {
            setState(() {
              _isWholesale = index == 1;
            });
          },
          borderRadius: BorderRadius.circular(14),
          selectedColor: const Color(0xFF7B1E1E),
          fillColor: Colors.white,
          color: Colors.white,
          borderColor: Colors.transparent,
          selectedBorderColor: Colors.transparent,
          constraints: const BoxConstraints(
            minWidth: 60,
            minHeight: 26,
          ),
          children: const [
            Text(
              'Retail',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
            Text(
              'Wholesale',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ),
  ),
),



      body: _homeContent(),
    );
  }
}

/* ---------------- PRODUCT CARD ---------------- */

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback? onUpdate;

  const _ProductCard({
    required this.product,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
    this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Card(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              '/product_detail',
              arguments: product,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/product_detail',
                        arguments: product,
                      );
                    },
                    child: widgetForImagePath(product.image, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 6),
                Text(product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(product.unit,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                Text('₹${product.price}',
                    style: const TextStyle(
                        color: Color(0xFF7B1E1E), fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                qty == 0
                    ? ElevatedButton(
                        onPressed: onAdd,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B1E1E),
                        ),
                        child: const Text('Add'),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF7B1E1E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                                onPressed: onRemove,
                                icon: const Icon(Icons.remove, color: Colors.white)),
                            Text('$qty',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, color: Colors.white)),
                            IconButton(
                                onPressed: onAdd,
                                icon: const Icon(Icons.add, color: Colors.white)),
                          ],
                        ),
                      )
              ,
              if (onUpdate != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onUpdate,
                      child: const Text('Update'),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ---------------- CATEGORY CARD ---------------- */

class _CategoryCard extends StatelessWidget {
  final String? imagePath;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onUpdate;

  const _CategoryCard({
    this.imagePath,
    required this.label,
    required this.selected,
    required this.onTap,
    this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 90,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF7B1E1E) : const Color(0xFFFFF0F0),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: imagePath != null
                  ? widgetForImagePath(imagePath, width: 36, height: 36)
                  : const Icon(Icons.category),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12,
                  color: selected ? Colors.white : Colors.black),
            ),
                if (onUpdate != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: SizedBox(
                      height: 28,
                      child: OutlinedButton(
                        onPressed: onUpdate,
                        child: const Text('Update', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

/* ---------------- SEARCH HEADER ---------------- */

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _SearchBarDelegate({required this.child});

  @override
  Widget build(_, __, ___) => Container(color: Colors.white, child: child);

  @override
  double get maxExtent => 72;
  @override
  double get minExtent => 72;
  @override
  bool shouldRebuild(_) => false;
}
