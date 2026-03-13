import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'customization_screen.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<Design> _designs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      _designs = await ApiService.getDesigns(category: 'gallery');
    } catch (e) { _error = e.toString(); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gallery')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.error_outline, color: AppColors.error, size: 40),
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Colors.white54)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _load, child: const Text('Retry')),
                ]))
              : _designs.isEmpty
                  ? const EmptyState(icon: Icons.photo_library_outlined,
                      title: 'No gallery items yet',
                      subtitle: 'Check back soon for new styles.')
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(14),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, childAspectRatio: 0.68,
                          crossAxisSpacing: 14, mainAxisSpacing: 14,
                        ),
                        itemCount: _designs.length,
                        itemBuilder: (ctx, i) => DesignCard(
                          _designs[i],
                          onCustomize: _designs[i].isCustomizable
                              ? () => Navigator.push(ctx, MaterialPageRoute(
                                  builder: (_) => CustomizationScreen(design: _designs[i])))
                              : null,
                        ),
                      ),
                    ),
    );
  }
}
