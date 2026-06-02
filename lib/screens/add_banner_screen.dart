import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../src/api_repository.dart';

class AddBannerScreen extends StatefulWidget {
  const AddBannerScreen({Key? key}) : super(key: key);

  @override
  State<AddBannerScreen> createState() => _AddBannerScreenState();
}

class _AddBannerScreenState extends State<AddBannerScreen> {
  final _titleCtl = TextEditingController();
  final _descCtl = TextEditingController();
  Uint8List? _imageBytes;
  String? _imageName;
  bool _loading = false;

  final ApiRepository repo = ApiRepository();

  Future<void> _pickImage() async {
    final p = ImagePicker();
    final x = await p.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (x != null) {
      final bytes = await x.readAsBytes();
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _imageName = x.name;
      });
    }
  }

  Future<void> _submit() async {
    if (_titleCtl.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter title')));
      return;
    }
    setState(() => _loading = true);
    final ok = await repo.addBanner(title: _titleCtl.text, description: _descCtl.text, imageBytes: _imageBytes, filename: _imageName);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Banner added')));
      _titleCtl.clear();
      _descCtl.clear();
      setState(() {
        _imageBytes = null;
        _imageName = null;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add banner')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Banner'), backgroundColor: const Color(0xFF7B1E1E)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _titleCtl, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 8),
          TextField(controller: _descCtl, decoration: const InputDecoration(labelText: 'Description')),
          const SizedBox(height: 12),
          _imageBytes == null ? const SizedBox() : Image.memory(_imageBytes!, height: 150),
          Row(children: [
            ElevatedButton(onPressed: _pickImage, child: const Text('Pick Image')),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(onPressed: _loading ? null : _submit, child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Upload'))),
          ])
        ]),
      ),
    );
  }
}
