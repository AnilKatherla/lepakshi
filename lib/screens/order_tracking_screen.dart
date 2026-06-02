import 'package:flutter/material.dart';

class OrderTrackingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final orderId = args?['orderId'] ?? 'N/A';

    // Define order steps
    final steps = ['Ordered', 'Packed', 'Out for delivery', 'Delivered'];
    final currentStep = 2; // For demo: 0-based index, e.g., "Out for delivery"

    Color _getStepColor(int index) {
      if (index < currentStep) return Colors.green;
      if (index == currentStep) return const Color(0xFF7B1E1E); // Maroon
      return Colors.grey;
    }

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Order Tracking'),
          backgroundColor: const Color(0xFF7B1E1E),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order ID: $orderId',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Status: ${steps[currentStep]}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Expected Delivery: 3 days'),
              const SizedBox(height: 24),
              
              // Timeline tracker
              Column(
                children: List.generate(steps.length, (index) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Circle indicator
                      Column(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: _getStepColor(index),
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (index != steps.length - 1)
                            Container(
                              width: 4,
                              height: 50,
                              color: index < currentStep ? Colors.green : Colors.grey,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      // Step label
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: Text(
                          steps[index],
                          style: TextStyle(
                            fontWeight: index == currentStep ? FontWeight.bold : FontWeight.normal,
                            fontSize: 16,
                            color: _getStepColor(index),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const Spacer(),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.call),
                      label: const Text('Call Delivery'),
                      onPressed: () {
                        // TODO: integrate call delivery partner
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size.fromHeight(50),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.replay),
                      label: const Text('Reorder'),
                      onPressed: () {
                        // TODO: integrate reorder action
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7B1E1E),
                        minimumSize: const Size.fromHeight(50),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
