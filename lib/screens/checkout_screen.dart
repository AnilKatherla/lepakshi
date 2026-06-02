import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({Key? key}) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Selected indices
  int _selectedAddress = 0;
  int _selectedDay = 0;
  int _selectedSlot = 0;
  String _selectedPayment = 'COD';

  // Dummy data
  final List<String> addresses = [
    '123, MG Road, Bangalore',
    '456, Brigade Road, Bangalore'
  ];

  final List<String> days = ['Today', 'Tomorrow'];
  final List<String> slots = ['10:00 - 12:00', '12:00 - 2:00', '2:00 - 4:00', '4:00 - 6:00'];
  final List<String> payments = ['COD', 'UPI', 'Card'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: const Color(0xFF7B1E1E),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ---------------- ADDRESS ----------------
            const Text('Delivery Address',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...List.generate(addresses.length, (i) {
              return Card(
                color: _selectedAddress == i ? Colors.red[50] : Colors.white,
                child: ListTile(
                  title: Text(addresses[i]),
                  trailing: _selectedAddress == i
                      ? const Icon(Icons.check_circle, color: Colors.red)
                      : null,
                  onTap: () => setState(() => _selectedAddress = i),
                ),
              );
            }),
            TextButton.icon(
              onPressed: () {
                // navigate to add address screen
                Navigator.pushNamed(context, '/add_address');
              },
              icon: const Icon(Icons.add),
              label: const Text('Add New Address'),
            ),
            const SizedBox(height: 20),

            // ---------------- DELIVERY SLOT ----------------
            const Text('Delivery Slot',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: List.generate(days.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(days[i]),
                    selected: _selectedDay == i,
                    onSelected: (_) => setState(() => _selectedDay = i),
                    selectedColor: Colors.red[300],
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: List.generate(slots.length, (i) {
                return ChoiceChip(
                  label: Text(slots[i]),
                  selected: _selectedSlot == i,
                  onSelected: (_) => setState(() => _selectedSlot = i),
                  selectedColor: Colors.red[300],
                );
              }),
            ),
            const SizedBox(height: 20),

            // ---------------- PAYMENT MODE ----------------
            const Text('Payment Mode',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: List.generate(payments.length, (i) {
                return ChoiceChip(
                  label: Text(payments[i]),
                  selected: _selectedPayment == payments[i],
                  onSelected: (_) => setState(() => _selectedPayment = payments[i]),
                  selectedColor: Colors.red[300],
                );
              }),
            ),
            const SizedBox(height: 40),

            // ---------------- PLACE ORDER BUTTON ----------------
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7B1E1E)),
                onPressed: () async {
                  SharedPreferences prefs = await SharedPreferences.getInstance();
                  final token = prefs.getString('token');
                  if (token == null || token.isEmpty) {
                    // require login first
                    if (!mounted) return;
                    Navigator.pushNamed(context, '/login', arguments: {'returnTo': '/checkout'});
                    return;
                  }

                  // simulate order placement
                  Navigator.pushNamed(context, '/order_tracking',
                      arguments: {'orderId': 'ORD${DateTime.now().millisecondsSinceEpoch}'});
                },
                child: const Text('Place Order', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
