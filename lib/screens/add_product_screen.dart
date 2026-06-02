import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../src/api_repository.dart';
import '../src/models/category_model.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({Key? key}) : super(key: key);

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final ApiRepository repo = ApiRepository();
  List<CategoryModel> categories = [];
  int? _selectedCategoryId;

  final _nameCtl = TextEditingController();
  final _mrpCtl = TextEditingController();
  final _priceCtl = TextEditingController();
  final _discountCtl = TextEditingController();
  final _unitCtl = TextEditingController();
  final List<Uint8List> _imagesBytes = [];
  final List<String> _imageNames = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    categories = await repo.fetchCategories();
    if (!mounted) return;
    if (categories.isNotEmpty) setState(() => _selectedCategoryId = categories.first.id);
  }

  Future<void> _pickImage() async {
    final p = ImagePicker();
    final x = await p.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (x != null) {
      if (_imagesBytes.length >= 5) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Maximum 5 images allowed')));
        return;
      }
      final bytes = await x.readAsBytes();
      if (!mounted) return;
      setState(() {
        _imagesBytes.add(bytes);
        _imageNames.add(x.name);
      });
    }
  }

  Future<void> _submit() async {
    if (_nameCtl.text.isEmpty || _selectedCategoryId == null) return;
    setState(() => _loading = true);
    final ok = await repo.addProduct(
      categoryId: _selectedCategoryId!,
      name: _nameCtl.text,
      mrp: _mrpCtl.text,
      price: _priceCtl.text,
      discount: _discountCtl.text,
      unit: _unitCtl.text,
      imagesBytes: _imagesBytes,
      filenames: _imageNames,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product added')));
      _nameCtl.clear();
      _mrpCtl.clear();
      _priceCtl.clear();
      _discountCtl.clear();
      _unitCtl.clear();
      setState(() {
        _imagesBytes.clear();
        _imageNames.clear();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add product')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product'), backgroundColor: const Color(0xFF7B1E1E)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(children: [
            DropdownButtonFormField<int>(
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
            if (_imagesBytes.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _imagesBytes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Stack(children: [
                    Image.memory(_imagesBytes[i], height: 100, width: 100, fit: BoxFit.cover),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: GestureDetector(
                        onTap: () => setState(() { _imagesBytes.removeAt(i); _imageNames.removeAt(i); }),
                        child: Container(color: Colors.black54, child: const Icon(Icons.close, color: Colors.white, size: 18)),
                      ),
                    ),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            Row(children: [
              ElevatedButton(onPressed: _pickImage, child: const Text('Pick Image')),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(onPressed: _loading ? null : _submit, child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Upload'))),
            ])
          ]),
        ),
      ),
    );
  }
}
