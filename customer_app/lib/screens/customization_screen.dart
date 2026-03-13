import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class CustomizationScreen extends StatefulWidget {
  final Design? design;
  const CustomizationScreen({super.key, this.design});
  @override State<CustomizationScreen> createState() => _CustomizationScreenState();
}

class _CustomizationScreenState extends State<CustomizationScreen> {
  final _form = GlobalKey<FormState>();
  final _name  = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  final _bust = TextEditingController(), _waist  = TextEditingController();
  final _hips = TextEditingController(), _length = TextEditingController();
  final _shoulder = TextEditingController(), _sleeve = TextEditingController();

  String? _color, _size, _fabric, _sleeve_style, _neck;
  XFile? _refImage;
  bool _loading = false;

  final _colors  = ['Black','White','Navy Blue','Red','Emerald Green','Burgundy','Gold','Nude','Custom'];
  final _sizes   = ['XS','S','M','L','XL','XXL','Custom'];
  final _fabrics = ['Cotton','Silk','Linen','Velvet','Chiffon','Satin','Lace','Wool'];
  final _sleeves = ['Sleeveless','Short Sleeve','3/4 Sleeve','Long Sleeve','Bell Sleeve','Puff Sleeve'];
  final _necks   = ['Round Neck','V-Neck','Square Neck','Off-Shoulder','Halter','Turtleneck','Sweetheart'];

  @override
  void dispose() {
    for (final c in [_name,_email,_phone,_notes,_bust,_waist,_hips,_length,_shoulder,_sleeve]) c.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (img != null) setState(() => _refImage = img);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final fields = <String, String>{
        'customerName': _name.text.trim(),
        'email':        _email.text.trim(),
        'phone':        _phone.text.trim(),
        'customNotes':  _notes.text.trim(),
        if (widget.design != null) 'designId': widget.design!.id,
        if (_color  != null) 'selectedColor': _color!,
        if (_size   != null) 'size':          _size!,
        if (_fabric != null) 'fabricType':    _fabric!,
        if (_sleeve_style != null) 'sleeveStyle': _sleeve_style!,
        if (_neck   != null) 'neckDesign':    _neck!,
        if (_bust.text.isNotEmpty)    'bust':     _bust.text.replaceAll(RegExp(r'[^0-9.]'), ''),
        if (_waist.text.isNotEmpty)   'waist':    _waist.text.replaceAll(RegExp(r'[^0-9.]'), ''),
        if (_hips.text.isNotEmpty)    'hips':     _hips.text.replaceAll(RegExp(r'[^0-9.]'), ''),
        if (_length.text.isNotEmpty)  'length':   _length.text.replaceAll(RegExp(r'[^0-9.]'), ''),
        if (_shoulder.text.isNotEmpty)'shoulder': _shoulder.text.replaceAll(RegExp(r'[^0-9.]'), ''),
        if (_sleeve.text.isNotEmpty)  'sleeve':   _sleeve.text.replaceAll(RegExp(r'[^0-9.]'), ''),
      };

      final result = await ApiService.submitCustomOrder(fields, _refImage);
      if (!mounted) return;

      final orderId = result['data']?['_id'] ?? '';
      showDialog(context: context, barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Row(children: [
            Icon(Icons.check_circle, color: AppColors.success),
            SizedBox(width: 8),
            Expanded(child: Text('Order Submitted!', style: TextStyle(color: Colors.white, fontSize: 18))),
          ]),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your customization request has been submitted successfully.',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 12),
              Container(padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Order ID:', style: TextStyle(color: AppColors.textMedium, fontSize: 12)),
                  const SizedBox(height: 4),
                  SelectableText(orderId, style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                ])),
              const SizedBox(height: 8),
              const Text('Save your Order ID to track your order status.',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
            ]),
          actions: [
            ElevatedButton(
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.design != null ? 'Customize: ${widget.design!.title}' : 'Custom Order'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(key: _form, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.design != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 0.85,
                  child: FHImage(widget.design!.imageURL, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 20),
            ],
            _section('Contact Details'),
            _field(_name,  'Full Name *', required: true),
            _field(_email, 'Email Address *', required: true, keyboard: TextInputType.emailAddress),
            _field(_phone, 'Phone Number', keyboard: TextInputType.phone),

            _section('Design Preferences'),
            _dropdown('Color', _colors, _color, (v) => setState(() => _color = v)),
            _dropdown('Size', _sizes, _size, (v) => setState(() => _size = v)),
            _dropdown('Fabric Type', _fabrics, _fabric, (v) => setState(() => _fabric = v)),
            _dropdown('Sleeve Style', _sleeves, _sleeve_style, (v) => setState(() => _sleeve_style = v)),
            _dropdown('Neck Design', _necks, _neck, (v) => setState(() => _neck = v)),

            _section('Measurements (cm)'),
            Row(children: [
              Expanded(child: _field(_bust,    'Bust', keyboard: TextInputType.number)),     const SizedBox(width: 10),
              Expanded(child: _field(_waist,   'Waist', keyboard: TextInputType.number)),
            ]),
            Row(children: [
              Expanded(child: _field(_hips,    'Hips', keyboard: TextInputType.number)),     const SizedBox(width: 10),
              Expanded(child: _field(_length,  'Length', keyboard: TextInputType.number)),
            ]),
            Row(children: [
              Expanded(child: _field(_shoulder,'Shoulder', keyboard: TextInputType.number)), const SizedBox(width: 10),
              Expanded(child: _field(_sleeve,  'Sleeve', keyboard: TextInputType.number)),
            ]),

            _section('Additional Information'),
            TextFormField(
              controller: _notes, maxLines: 3,
              decoration: const InputDecoration(labelText: 'Custom Notes'),
            ),
            const SizedBox(height: 14),

            // Reference image
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 120, width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface, borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white12),
                ),
                child: _refImage != null
                    ? ClipRRect(borderRadius: BorderRadius.circular(10),
                        child: FutureBuilder<Uint8List>(
                          future: _refImage!.readAsBytes(),
                          builder: (_, snap) => snap.hasData
                              ? Image.memory(snap.data!, fit: BoxFit.contain)
                              : const Center(child: CircularProgressIndicator()),
                        ))
                    : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.add_photo_alternate_outlined, color: Colors.white38, size: 36),
                        SizedBox(height: 6),
                        Text('Add Reference Image (optional)',
                          style: TextStyle(color: Colors.white38, fontSize: 13)),
                      ]),
              ),
            ),
            const SizedBox(height: 24),
            LoadingButton(isLoading: _loading, label: 'SUBMIT ORDER', onPressed: _submit),
            const SizedBox(height: 30),
          ],
        )),
      ),
    );
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: AppColors.secondary,
          fontWeight: FontWeight.bold, fontSize: 15)),
      const SizedBox(height: 4),
      Container(height: 1.5, width: 40, color: AppColors.secondary.withOpacity(0.5)),
    ]),
  );

  Widget _field(TextEditingController ctrl, String label,
      {bool required = false, TextInputType? keyboard}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl, keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
        validator: required ? (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null : null,
      ),
    );

  Widget _dropdown(String label, List<String> items, String? value, ValueChanged<String?> onChanged) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        isExpanded: true, // Fixes potential RenderFlex overflow if text is too long
        value: value,
        decoration: InputDecoration(labelText: label),
        dropdownColor: AppColors.surface,
        items: items.map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
        onChanged: onChanged,
      ),
    );
}
