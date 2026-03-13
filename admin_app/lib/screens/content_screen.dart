import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../services/admin_api.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class ContentScreen extends StatefulWidget {
  const ContentScreen({super.key});
  @override State<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends State<ContentScreen> {
  List<Design> _designs = [];
  String _category = 'All';
  bool _loading = true;
  String? _error;

  final _categories = ['All', 'collection', 'new_arrival', 'gallery'];
  final _labels     = {'collection': 'Collection', 'new_arrival': 'New Arrival', 'gallery': 'Gallery'};

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      _designs = await AdminApi.getDesigns(
          category: _category == 'All' ? null : _category);
    } catch (e) { _error = e.toString(); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _delete(Design d) async {
    final ok = await showDialog<bool>(context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Design', style: TextStyle(color: Colors.white)),
        content: Text('Delete "${d.title}"? This cannot be undone.',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete')),
        ],
      ));
    if (ok != true) return;
    try {
      await AdminApi.deleteDesign(d.id);
      _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Design deleted'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Content Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const UploadDesignScreen()))
          .then((_) => _load()),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Upload Design'),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.black,
      ),
      body: Column(children: [

        // ── Category filter ────────────────────────────────────────────────────
        SizedBox(height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            itemCount: _categories.length,
            itemBuilder: (_, i) {
              final c = _categories[i];
              final label = c == 'All' ? 'All' : (_labels[c] ?? c);
              final active = _category == c;
              return GestureDetector(
                onTap: () { setState(() => _category = c); _load(); },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: active ? AppColors.secondary : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: active
                        ? AppColors.secondary : Colors.white12),
                  ),
                  alignment: Alignment.center,
                  child: Text(label, style: TextStyle(
                    color: active ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.w600, fontSize: 12,
                  )),
                ),
              );
            },
          ),
        ),

        // ── Design grid ────────────────────────────────────────────────────────
        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error, size: 40),
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: Colors.white54)),
                    const SizedBox(height: 14),
                    ElevatedButton(onPressed: _load, child: const Text('Retry')),
                  ]))
              : _designs.isEmpty
                  ? EmptyState(icon: Icons.image_outlined,
                      title: 'No designs yet',
                      subtitle: 'Tap the button below to upload your first design')
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 100),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, childAspectRatio: 0.72,
                          crossAxisSpacing: 14, mainAxisSpacing: 14,
                        ),
                        itemCount: _designs.length,
                        itemBuilder: (_, i) => _DesignCard(
                          design: _designs[i],
                          categoryLabel: _labels[_designs[i].category] ?? _designs[i].category,
                          onDelete: () => _delete(_designs[i]),
                        ),
                      ),
                    ),
        ),
      ]),
    );
  }
}

// ─── Design Card (admin version) ──────────────────────────────────────────────
class _DesignCard extends StatelessWidget {
  final Design design;
  final String categoryLabel;
  final VoidCallback onDelete;

  const _DesignCard({required this.design, required this.categoryLabel, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: FHImage(design.imageURL, fit: BoxFit.cover,
              width: double.infinity)),
          Padding(padding: const EdgeInsets.all(10), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(design.title, style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold,
                  fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Row(children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.secondary.withOpacity(0.3))),
                  child: Text(categoryLabel, style: const TextStyle(
                      color: AppColors.secondary, fontSize: 10, fontWeight: FontWeight.w600))),
                if (design.price != null) ...[
                  const Spacer(),
                  Text('GH₵ ${design.price!.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppColors.secondary, fontSize: 12)),
                ],
              ]),
            ]),
          ),
        ]),

        // Delete button
        Positioned(top: 8, right: 8,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.85),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.delete_outline,
                  color: Colors.white, size: 16),
            ),
          )),
      ]),
    );
  }
}

// ─── Upload Design Screen ─────────────────────────────────────────────────────
class UploadDesignScreen extends StatefulWidget {
  const UploadDesignScreen({super.key});
  @override State<UploadDesignScreen> createState() => _UploadDesignScreenState();
}

class _UploadDesignScreenState extends State<UploadDesignScreen> {
  final _form  = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc  = TextEditingController();
  final _price = TextEditingController();
  final _tags  = TextEditingController();

  String _category = 'collection';
  bool _customizable = true;
  XFile? _image;
  bool _loading = false;

  final _cats = [
    {'value': 'collection',  'label': 'New Collection'},
    {'value': 'new_arrival', 'label': 'New Arrival'},
    {'value': 'gallery',     'label': 'Gallery'},
  ];

  @override
  void dispose() {
    _title.dispose(); _desc.dispose();
    _price.dispose(); _tags.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final img = await ImagePicker().pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (img != null) setState(() => _image = img);
  }

  Future<void> _upload() async {
    if (!_form.currentState!.validate()) return;
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select an image'),
          backgroundColor: AppColors.error));
      return;
    }
    setState(() => _loading = true);
    try {
      final fields = <String, String>{
        'title':           _title.text.trim(),
        'description':     _desc.text.trim(),
        'category':        _category,
        'isCustomizable':  _customizable.toString(),
        if (_price.text.isNotEmpty) 'price': _price.text.trim(),
        if (_tags.text.isNotEmpty)  'tags':  _tags.text.trim(),
      };
      await AdminApi.uploadDesign(fields, _image!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Design uploaded successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating));
      Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e'),
              backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload New Design')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // ── Image picker ──────────────────────────────────────────────────
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _image != null ? AppColors.secondary : Colors.white12,
                    width: _image != null ? 2 : 1),
                ),
                child: _image != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: FutureBuilder<Uint8List>(
                          future: _image!.readAsBytes(),
                          builder: (_, snap) => snap.hasData
                              ? Image.memory(snap.data!, fit: BoxFit.contain)
                              : const Center(child: CircularProgressIndicator()),
                        ))
                    : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.add_photo_alternate_outlined,
                            color: Colors.white24, size: 52),
                        const SizedBox(height: 12),
                        const Text('Tap to select image',
                            style: TextStyle(color: Colors.white38, fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text('JPG, PNG, WebP — max 5MB',
                            style: TextStyle(color: Colors.white24, fontSize: 12)),
                      ]),
              ),
            ),
            const SizedBox(height: 22),

            // ── Title ─────────────────────────────────────────────────────────
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Design Title *',
                prefixIcon: Icon(Icons.drive_file_rename_outline)),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Title is required' : null,
            ),
            const SizedBox(height: 14),

            // ── Category ──────────────────────────────────────────────────────
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category *'),
              items: _cats.map((c) => DropdownMenuItem(
                  value: c['value'],
                  child: Text(c['label']!))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),

            // ── Description ───────────────────────────────────────────────────
            TextFormField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.description_outlined)),
            ),
            const SizedBox(height: 14),

            // ── Price & Tags row ──────────────────────────────────────────────
            Row(children: [
              Expanded(child: TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Price (GH₵)',
                  prefixText: 'GH₵ ',
                ),
              )),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(
                controller: _tags,
                decoration: const InputDecoration(
                  labelText: 'Tags',
                  hintText: 'e.g. gown, formal',
                ),
              )),
            ]),
            const SizedBox(height: 14),

            // ── Customizable toggle ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Allow Customization',
                            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Customers can request custom orders for this design',
                            style: TextStyle(color: AppColors.textMedium, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Switch(
                    value: _customizable,
                    activeColor: AppColors.secondary,
                    onChanged: (v) => setState(() => _customizable = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            LoadingButton(
              isLoading: _loading,
              label: 'UPLOAD DESIGN',
              icon: Icons.cloud_upload_outlined,
              onPressed: _upload,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
