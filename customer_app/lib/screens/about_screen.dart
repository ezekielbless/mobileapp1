import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: SingleChildScrollView(
        child: Column(children: [
          // Banner
          Container(height: 220, width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A1A2E), Color(0xFF2D1B4E)],
                begin: Alignment.topLeft, end: Alignment.bottomRight)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 90, height: 90, decoration: BoxDecoration(
                shape: BoxShape.circle, color: AppColors.secondary.withOpacity(0.15),
                border: Border.all(color: AppColors.secondary, width: 2)),
                child: const Icon(Icons.diamond_outlined, color: AppColors.secondary, size: 44)),
              const SizedBox(height: 14),
              const Text('FASHIONHUB', style: TextStyle(color: AppColors.secondary,
                  fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 4)),
              const SizedBox(height: 4),
              const Text('Where Style Meets Craftsmanship',
                style: TextStyle(color: Colors.white54, fontSize: 13)),
            ])),

          Padding(padding: const EdgeInsets.all(24), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [

            _section('Our Story'),
            const Text(
              'FashionHub was founded with a singular vision: to make luxury, '
              'custom-tailored fashion accessible to everyone. We believe that '
              'every person deserves clothing that fits perfectly and expresses '
              'their unique personality.',
              style: TextStyle(color: Colors.white70, height: 1.7)),

            _section('What We Do'),
            const Text(
              'We specialise in bespoke fashion design — from elegant evening '
              'gowns to everyday chic. Every piece is handcrafted with premium '
              'materials, tailored precisely to your measurements.',
              style: TextStyle(color: Colors.white70, height: 1.7)),

            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
              children: const [
                _FeatureCard(icon: Icons.design_services, label: 'Custom Designs'),
                _FeatureCard(icon: Icons.straighten, label: 'Perfect Fit'),
                _FeatureCard(icon: Icons.workspace_premium, label: 'Premium Quality'),
                _FeatureCard(icon: Icons.speed, label: 'Fast Delivery'),
              ]),

            _section('Contact Us'),
            _contactRow(Icons.email_outlined, 'hello@fashionhub.com'),
            _contactRow(Icons.phone_outlined,  '+233 XX XXX XXXX'),
            _contactRow(Icons.location_on_outlined, 'Accra, Ghana'),

            const SizedBox(height: 20),
          ])),
        ]),
      ),
    );
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: AppColors.secondary,
          fontWeight: FontWeight.bold, fontSize: 17)),
      const SizedBox(height: 4),
      Container(height: 2, width: 40, color: AppColors.secondary.withOpacity(0.5)),
    ]));

  Widget _contactRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Icon(icon, color: AppColors.secondary, size: 18),
      const SizedBox(width: 10),
      Text(text, style: const TextStyle(color: Colors.white70, fontSize: 14)),
    ]));
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureCard({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.white10)),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, color: AppColors.secondary, size: 26),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12),
        textAlign: TextAlign.center),
    ]));
}
