import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../src/api_repository.dart';
import '../src/models/product_model.dart';
import '../src/models/category_model.dart';
import '../src/image_helper.dart';

class UpdateProductScreen extends StatefulWidget {
  const UpdateProductScreen({Key? key}) : super(key: key);

  @override
  State<UpdateProductScreen> createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateProductScreen> {
  late ProductModel product;
  final ApiRepository repo = ApiRepository();
  List<CategoryModel> categories = [];

  int? _selectedCategoryId;
  final _nameCtl = TextEditingController();
  final _mrpCtl = TextEditingController();
  final _priceCtl = TextEditingController();
  final _discountCtl = TextEditingController();
  final _unitCtl = TextEditingController();
  Uint8List? _imageBytes;
  String? _imageName;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg is ProductModel) {
      product = arg;
      _nameCtl.text = product.name;
      _mrpCtl.text = product.mrp.toString();
      _priceCtl.text = product.price.toString();
      _discountCtl.text = product.discount.toString();
      _unitCtl.text = product.unit;
      _selectedCategoryId = product.categoryId;
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    categories = await repo.fetchCategories();
    if (!mounted) return;
    if (categories.isNotEmpty && _selectedCategoryId == null) setState(() => _selectedCategoryId = categories.first.id);
  }

  Future<void> _pickImage() async {
    final p = ImagePicker();
    final x = await p.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (x != null) {
      final bytes = await x.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName = x.name;
      });
    }
  }

  Future<void> _update() async {
    setState(() => _loading = true);
    final ok = await repo.updateProduct(productId: product.id, categoryId: _selectedCategoryId ?? product.categoryId, name: _nameCtl.text, mrp: _mrpCtl.text, price: _priceCtl.text, discount: _discountCtl.text, unit: _unitCtl.text, imagesBytes: _imageBytes != null ? [ _imageBytes! ] : null, filenames: _imageName != null ? [_imageName!] : null);
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Product updated' : 'Failed to update')));
    if (ok) Navigator.pop(context);
  }

  Future<void> _delete() async {
    setState(() => _loading = true);
    final ok = await repo.deleteProduct(productId: product.id);
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Product deleted' : 'Failed to delete')));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Product'), backgroundColor: const Color(0xFF7B1E1E)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(children: [
            DropdownButtonFormField<int>(
              key: ValueKey<int>(_selectedCategoryId ?? -1),
              initialValue: _selectedCategoryId,
              items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => setState(() => _selectedCategoryId = v),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 8),
            TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 8),
            TextField(controller: _mrpCtl, decoration: const InputDecoration(labelText: 'MRP')),
            const SizedBox(height: 8),
            TextField(controller: _priceCtl, decoration: const InputDecoration(labelText: 'Price')),
            const SizedBox(height: 8),
            TextField(controller: _discountCtl, decoration: const InputDecoration(labelText: 'Discount')),
            const SizedBox(height: 8),
            TextField(controller: _unitCtl, decoration: const InputDecoration(labelText: 'Unit')),
            const SizedBox(height: 12),
            _imageBytes == null ? widgetForImagePath(product.image) : Image.memory(_imageBytes!, height: 150),
            Row(children: [
              ElevatedButton(onPressed: _pickImage, child: const Text('Change Image')),
              const SizedBox(width: 12),
              ElevatedButton(onPressed: _loading ? null : _update, child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Update')),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: _loading ? null : _delete, child: const Text('Delete', style: TextStyle(color: Colors.red))),
            ])
          ]),
        ),
      ),
    );
  }
}
