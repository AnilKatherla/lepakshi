import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddAddressScreen extends StatefulWidget {
  final Map<String, dynamic>? existingAddress;

  const AddAddressScreen({this.existingAddress, Key? key}) : super(key: key);

  @override
  _AddAddressScreenState createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _altPhone = TextEditingController();
  final _line1 = TextEditingController();
  final _line2 = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  final _landmark = TextEditingController();
  final _instructions = TextEditingController();

  String _addressType = 'Home';
  bool _isDefault = false;
  bool _saving = false;

  final List<String> _addressTypes = ['Home', 'Work', 'Other'];

  @override
  void initState() {
    super.initState();
    if (widget.existingAddress != null) {
      final a = widget.existingAddress!;
      _name.text = a['name'] ?? '';
      _phone.text = a['phone'] ?? '';
      _altPhone.text = a['altPhone'] ?? '';
      _line1.text = a['line1'] ?? '';
      _line2.text = a['line2'] ?? '';
      _city.text = a['city'] ?? '';
      _state.text = a['state'] ?? '';
      _pincode.text = a['pincode'] ?? '';
      _landmark.text = a['landmark'] ?? '';
      _instructions.text = a['instructions'] ?? '';
      _addressType = a['type'] ?? 'Home';
      _isDefault = a['isDefault'] ?? false;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _altPhone.dispose();
    _line1.dispose();
    _line2.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    _landmark.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required TextEditingController ctl,
    required String label,
    String? prefix,
    String? hint,
    int? maxLength,
    bool isRequired = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: ctl,
      keyboardType: keyboardType,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        hintText: hint,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      validator: (v) {
        if (isRequired && (v == null || v.trim().isEmpty)) return 'Enter $label';
        if (label == 'Phone Number' && (v == null || v.length != 10))
          return 'Enter 10-digit phone';
        if (label == 'Alternate Phone' && v != null && v.isNotEmpty && v.length != 10)
          return 'Enter 10-digit phone';
        if (label == 'Pincode' && (v == null || v.length != 6)) return 'Enter 6-digit pincode';
        return null;
      },
      style: const TextStyle(fontSize: 16),
    );
  }

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('saved_addresses') ?? '[]';
    final list = jsonDecode(raw) as List<dynamic>;

    final addr = {
      'id': widget.existingAddress?['id'] ?? DateTime.now().millisecondsSinceEpoch,
      'name': _name.text.trim(),
      'phone': _phone.text.trim(),
      'altPhone': _altPhone.text.trim(),
      'line1': _line1.text.trim(),
      'line2': _line2.text.trim(),
      'city': _city.text.trim(),
      'state': _state.text.trim(),
      'pincode': _pincode.text.trim(),
      'landmark': _landmark.text.trim(),
      'instructions': _instructions.text.trim(),
      'type': _addressType,
      'isDefault': _isDefault,
    };

    if (widget.existingAddress != null) {
      // Replace existing
      final index = list.indexWhere((e) => jsonDecode(e)['id'] == widget.existingAddress!['id']);
      if (index != -1) list[index] = jsonEncode(addr);
    } else {
      list.add(jsonEncode(addr));
    }

    await prefs.setString('saved_addresses', jsonEncode(list));

    setState(() => _saving = false);
    Navigator.of(context).pop(addr);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingAddress != null ? 'Edit Address' : 'Add Address'),
        backgroundColor: const Color(0xFF7B1E1E),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(ctl: _name, label: 'Full Name'),
              const SizedBox(height: 12),
              _buildTextField(ctl: _phone, label: 'Phone Number', prefix: '+91 ', keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildTextField(ctl: _altPhone, label: 'Alternate Phone', prefix: '+91 ', keyboardType: TextInputType.number, isRequired: false),
              const SizedBox(height: 12),
              _buildTextField(ctl: _line1, label: 'Address Line 1'),
              const SizedBox(height: 12),
              _buildTextField(ctl: _line2, label: 'Address Line 2', isRequired: false),
              const SizedBox(height: 12),
              _buildTextField(ctl: _city, label: 'City'),
              const SizedBox(height: 12),
              _buildTextField(ctl: _state, label: 'State'),
              const SizedBox(height: 12),
              _buildTextField(ctl: _pincode, label: 'Pincode', keyboardType: TextInputType.number, maxLength: 6),
              const SizedBox(height: 12),
              _buildTextField(ctl: _landmark, label: 'Landmark', isRequired: false),
              const SizedBox(height: 12),
              _buildTextField(ctl: _instructions, label: 'Delivery Instructions', isRequired: false),
              const SizedBox(height: 16),

              // Address Type
              Row(
                children: _addressTypes.map((type) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(type),
                      selected: _addressType == type,
                      onSelected: (_) => setState(() => _addressType = type),
                      selectedColor: Colors.red[300],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              // Default checkbox
              CheckboxListTile(
                value: _isDefault,
                onChanged: (v) => setState(() => _isDefault = v ?? false),
                title: const Text('Set as default address'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7B1E1E)),
                  onPressed: _saving ? null : _saveAddress,
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(widget.existingAddress != null ? 'Update Address' : 'Save Address', style: const TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
