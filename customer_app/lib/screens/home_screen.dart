import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'gallery_screen.dart';
import 'collection_screen.dart';
import 'inquiry_screen.dart';
import 'order_tracking_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _tabs = const [
    _HomeTab(), GalleryScreen(), OrderTrackingScreen(), InquiryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined),         activeIcon: Icon(Icons.home),            label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined),    activeIcon: Icon(Icons.grid_view),       label: 'Gallery'),
          BottomNavigationBarItem(icon: Icon(Icons.track_changes_outlined),activeIcon: Icon(Icons.track_changes),   label: 'Track'),
          BottomNavigationBarItem(icon: Icon(Icons.mail_outline),          activeIcon: Icon(Icons.mail),            label: 'Inquire'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FashionHub')),
      body: SingleChildScrollView(
        child: Column(children: [
          // ── Hero Banner ──────────────────────────────────────────────────────
          Container(
            height: 300, width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF1A1A2E), Color(0xFF2D1B4E)],
              ),
            ),
            child: Stack(children: [
              Positioned(top: -40, right: -40,
                child: Container(width: 200, height: 200,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: AppColors.secondary.withOpacity(0.08)))),
              Positioned(bottom: -60, left: -30,
                child: Container(width: 160, height: 160,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: AppColors.secondary.withOpacity(0.06)))),
              Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.secondary),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('LUXURY FASHION',
                        style: TextStyle(color: AppColors.secondary, fontSize: 10,
                          letterSpacing: 3, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 14),
                    const Text('Designed\nFor You',
                      style: TextStyle(color: Colors.white, fontSize: 36,
                        fontWeight: FontWeight.bold, height: 1.2)),
                    const SizedBox(height: 10),
                    const Text('Custom fashion tailored to your perfect\nmeasurements and unique style.',
                      style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.6)),
                    const SizedBox(height: 22),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const GalleryScreen())),
                      icon: const Icon(Icons.grid_view, size: 18),
                      label: const Text('Explore Gallery'),
                    ),
                  ],
                ),
              ),
            ]),
          ),

          // ── Navigation Cards ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Browse', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Container(height: 2, width: 50, color: AppColors.secondary,
                margin: const EdgeInsets.only(bottom: 18)),
              GridView.count(
                crossAxisCount: 2, shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14, mainAxisSpacing: 14,
                childAspectRatio: 1.3,
                children: [
                  _NavCard(icon: Icons.collections_outlined, label: 'New Collection',
                    color: const Color(0xFF1A1A2E),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const CollectionScreen(category: 'collection', title: 'New Collection')))),
                  _NavCard(icon: Icons.new_releases_outlined, label: 'New Arrivals',
                    color: const Color(0xFF7B3F00),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const CollectionScreen(category: 'new_arrival', title: 'New Arrivals')))),
                  _NavCard(icon: Icons.photo_library_outlined, label: 'Gallery',
                    color: const Color(0xFF1B4332),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const GalleryScreen()))),
                  _NavCard(icon: Icons.info_outline, label: 'About Us',
                    color: const Color(0xFF37474F),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const AboutScreen()))),
                ],
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _NavCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(14),
    child: Container(
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))]),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: Colors.white, size: 30),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
          textAlign: TextAlign.center),
      ]),
    ),
  );
}
