import 'package:flutter/material.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final categories = ['Spices', 'Dry Fruits', 'Oils', 'Masalas'];

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text('Categories')),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: categories.length,
          itemBuilder: (context, i) => ListTile(
            title: Text(categories[i]),
            onTap: () => Navigator.pushNamed(context, '/product_list', arguments: {'category': categories[i]}),
          ),
        ),
      ),
    );
  }
}
