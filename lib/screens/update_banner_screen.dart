import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../src/image_helper.dart';
import '../src/api_repository.dart';
import '../src/models/banner_model.dart';

class UpdateBannerScreen extends StatefulWidget {
  const UpdateBannerScreen({Key? key}) : super(key: key);

  @override
  State<UpdateBannerScreen> createState() => _UpdateBannerScreenState();
}

class _UpdateBannerScreenState extends State<UpdateBannerScreen> {
  late BannerModel banner;
  final _titleCtl = TextEditingController();
  final _descCtl = TextEditingController();
  Uint8List? _imageBytes;
  String? _imageName;
  bool _loading = false;

  final ApiRepository repo = ApiRepository();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg is BannerModel) {
      banner = arg;
  _titleCtl.text = banner.title;
      _descCtl.text = '';
    }
  }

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

  Future<void> _update() async {
    setState(() => _loading = true);
    final ok = await repo.updateBanner(bannerId: banner.id, title: _titleCtl.text, description: _descCtl.text, imageBytes: _imageBytes, filename: _imageName);
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Banner updated' : 'Failed to update')));
    if (ok) Navigator.pop(context);
  }

  Future<void> _delete() async {
    setState(() => _loading = true);
    final ok = await repo.deleteBanner(bannerId: banner.id);
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Banner deleted' : 'Failed to delete')));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Banner'), backgroundColor: const Color(0xFF7B1E1E)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _titleCtl, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 8),
          TextField(controller: _descCtl, decoration: const InputDecoration(labelText: 'Description')),
          const SizedBox(height: 12),
          _imageBytes == null ? widgetForImagePath(banner.image) : Image.memory(_imageBytes!, height: 150),
          Row(children: [
            ElevatedButton(onPressed: _pickImage, child: const Text('Change Image')),
            const SizedBox(width: 12),
            ElevatedButton(onPressed: _loading ? null : _update, child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Update')),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: _loading ? null : _delete, child: const Text('Delete', style: TextStyle(color: Colors.red))),
          ])
        ]),
      ),
    );
  }
}
