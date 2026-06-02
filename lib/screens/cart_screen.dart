import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../src/image_helper.dart'; // widgetForImagePath
import '../src/api_repository.dart';

class CartScreen extends StatefulWidget {
  final bool fromHomeTab; // hide back button if true
  const CartScreen({Key? key, this.fromHomeTab = false}) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<String, dynamic>> cartItems = [];
  final double deliveryCharge = 50.0;

  final List<Map<String, dynamic>> coupons = [
    {"code": "LEPAKSHI10", "discount": 10, "desc": "Flat ₹10 off"},
    {"code": "SPICE20", "discount": 20, "desc": "Flat ₹20 off"},
    {"code": "FESTIVE50", "discount": 50, "desc": "Flat ₹50 off on orders above ₹500"}
  ];

  Map<String, dynamic>? appliedCoupon;
  final _couponController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    try {
      final repo = ApiRepository();
      final list = await repo.fetchCart(1);
      if (!mounted) return;
      setState(() {
        cartItems = list
            .map((e) => {
                  'id': e['id'],
                  'title': e['title'],
                  'price': e['price'],
                  'quantity': e['quantity'],
                  'image': e['image'],
                  'stockQty': e['stockQty'] ?? 100,
                })
            .toList();
      });
    } catch (ex) {
      // Fallback to local file if API fails
      final jsonStr = await rootBundle.loadString('assets/data/cart.json');
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      if (!mounted) return;
      setState(() {
        cartItems = jsonList.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    }
  }

  void _updateQuantity(int index, int delta) {
    () async {
      final repo = ApiRepository();
      final item = cartItems[index];
      int qty = item['quantity'] ?? 1;
      final newQty = (qty + delta) < 1 ? 1 : (qty + delta);
      if (newQty > (item['stockQty'] ?? 100)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quantity exceeds stock')));
        return;
      }
      final cartId = item['id'];
      final price = (item['price'] as num).toInt();
      final ok = await repo.updateCart(cartId: cartId, quantity: newQty, price: price * newQty);
      if (ok) {
        if (!mounted) return;
        setState(() {
          item['quantity'] = newQty;
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update cart')));
      }
    }();
  }

  void _removeItem(int index) => setState(() => cartItems.removeAt(index));

  double get subtotal =>
      cartItems.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));

  double get couponDiscount =>
      appliedCoupon != null ? appliedCoupon!['discount'].toDouble() : 0;

  double get total => subtotal - couponDiscount + (cartItems.isNotEmpty ? deliveryCharge : 0);

  void _showCoupons() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void _applyManualCoupon() {
              final code = _couponController.text.trim().toUpperCase();
              final coupon = coupons.firstWhere(
                  (c) => c['code'].toString().toUpperCase() == code,
                  orElse: () => {});
              if (coupon.isNotEmpty) {
                setState(() => appliedCoupon = coupon);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid coupon code')),
                );
              }
            }

            return Container(
              padding: const EdgeInsets.all(12),
              height: 360,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Available Coupons',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: coupons.length,
                      itemBuilder: (_, index) {
                        final coupon = coupons[index];
                        return ListTile(
                          title: Text(coupon['code']),
                          subtitle: Text(coupon['desc']),
                          trailing: appliedCoupon?['code'] == coupon['code']
                              ? const Icon(Icons.check, color: Colors.green)
                              : null,
                          onTap: () {
                            setState(() => appliedCoupon = coupon);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  const Text('Or enter coupon code manually'),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          decoration: const InputDecoration(
                            hintText: 'Enter coupon code',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _applyManualCoupon,
                        child: const Text('Apply'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B1E1E),
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => appliedCoupon = null);
                      Navigator.pop(context);
                    },
                    child: const Text('Remove Coupon', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
        //automaticallyImplyLeading: !widget.fromHomeTab, // <-- hide back if from Home tab
        backgroundColor: const Color(0xFF7B1E1E),
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Dismissible(
                        key: ValueKey(item['id']),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _removeItem(index),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: widgetForImagePath(item['image'], fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['title'],
                                          style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text('₹${item['price']}',
                                          style: const TextStyle(color: Color(0xFF7B1E1E))),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: IconButton(
                                        icon: const Icon(Icons.remove, size: 18),
                                        onPressed: () => _updateQuantity(index, -1),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Text('${item['quantity']}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold, fontSize: 16)),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: IconButton(
                                        icon: const Icon(Icons.add, size: 18),
                                        onPressed: () => _updateQuantity(index, 1),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _removeItem(index),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Apply Coupon Card
                      GestureDetector(
                        onTap: _showCoupons,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                appliedCoupon != null
                                    ? 'Applied: ${appliedCoupon!['code']}'
                                    : 'Apply Coupon',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const Icon(Icons.local_offer, color: Colors.orange),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (appliedCoupon != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Coupon Discount', style: TextStyle(fontSize: 16)),
                            Text('- ₹${couponDiscount.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 16, color: Colors.green)),
                          ],
                        ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal', style: TextStyle(fontSize: 16)),
                          Text('₹${subtotal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Delivery', style: TextStyle(fontSize: 16)),
                          Text(
                              '₹${cartItems.isNotEmpty ? deliveryCharge.toStringAsFixed(0) : 0}',
                              style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                      const Divider(height: 16, thickness: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total',
                              style:
                                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('₹${total.toStringAsFixed(0)}',
                              style:
                                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B1E1E),
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: cartItems.isEmpty
                            ? null
                            : () {
                                Navigator.pushNamed(context, '/checkout');
                              },
                        child: Text(
                          'Go to Checkout (${cartItems.length} items)',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
    );
  }
}
