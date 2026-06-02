import 'package:flutter/material.dart';

class OrdersScreen extends StatefulWidget {
  final bool fromHomeTab; // hide back button if opened from Home tab
  const OrdersScreen({Key? key, this.fromHomeTab = false}) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _orders = [];
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadInitialOrders();
    _scrollController.addListener(_scrollListener);
  }

  Future<void> _loadInitialOrders() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _orders = List.generate(10, (i) {
        return {
          'id': 'ORD${1000 + i}',
          'date': DateTime.now().subtract(Duration(days: i)).toString().split(' ')[0],
          'amount': (100 + i * 50),
          'status': i % 2 == 0 ? 'Delivered' : 'In Transit',
          'items': List.generate(1 + (i % 5), (j) {
            return {
              'name': 'Product ${j + 1}',
              'quantity': 1 + (j % 3),
              'price': 50 + j * 20,
            };
          }),
        };
      });
    });
  }

  Future<void> _loadMoreOrders() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);

    await Future.delayed(const Duration(seconds: 1));
    final nextOrders = List.generate(5, (i) {
      final index = _orders.length + i;
      return {
        'id': 'ORD${1000 + index}',
        'date': DateTime.now().subtract(Duration(days: index)).toString().split(' ')[0],
        'amount': (100 + index * 50),
        'status': index % 2 == 0 ? 'Delivered' : 'In Transit',
        'items': List.generate(1 + (index % 5), (j) {
          return {
            'name': 'Product ${j + 1}',
            'quantity': 1 + (j % 3),
            'price': 50 + j * 20,
          };
        }),
      };
    });

    setState(() {
      _orders.addAll(nextOrders);
      _loadingMore = false;
    });
  }

  Future<void> _refreshOrders() async {
    await _loadInitialOrders();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      _loadMoreOrders();
    }
  }

  Widget _statusBadge(String status) {
    // Choose explicit colors (text and background) to avoid deprecated
    // accessors on Color components.
    Color textColor;
    Color bgColor;
    switch (status) {
      case 'Delivered':
        textColor = const Color(0xFF4CAF50); // green
        bgColor = const Color.fromRGBO(76, 175, 80, 0.2);
        break;
      case 'In Transit':
        textColor = const Color(0xFFFF9800); // orange
        bgColor = const Color.fromRGBO(255, 152, 0, 0.2);
        break;
      default:
        textColor = const Color(0xFF9E9E9E); // grey
        bgColor = const Color.fromRGBO(158, 158, 158, 0.2);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
      child: Text(status, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
    );
  }

  void _showOrderItems(List<Map<String, dynamic>> items) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(12),
        height: 300,
        child: Column(
          children: [
            const Text(
              'Order Items',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item = items[i];
                  return ListTile(
                    title: Text(item['name']),
                    subtitle: Text('Qty: ${item['quantity']}'),
                    trailing: Text('₹${item['price']}'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orders'),
          //automaticallyImplyLeading: !widget.fromHomeTab,
          backgroundColor: const Color(0xFF7B1E1E),
        ),
        body: RefreshIndicator(
          onRefresh: _refreshOrders,
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(12),
            itemCount: _orders.length + 1,
            itemBuilder: (context, i) {
              if (i == _orders.length) {
                return _loadingMore
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: Center(child: CircularProgressIndicator()))
                    : const SizedBox.shrink();
              }

              final order = _orders[i];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order ID: ${order['id']}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Date: ${order['date']}'),
                      Text('Amount: ₹${order['amount']}'),
                      Text('Items: ${order['items'].length}'),
                      const SizedBox(height: 4),
                      _statusBadge(order['status']),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => _showOrderItems(order['items']),
                            child: const Text(
                              'View All Items',
                              style: TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/order_tracking',
                                arguments: {'orderId': order['id']},
                              );
                            },
                            child: const Text('Track'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
