import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../services/api_service.dart';

// ─── Network Image with shimmer ───────────────────────────────────────────────
class FHImage extends StatelessWidget {
  final String? path;
  final double? width, height;
  final BoxFit fit;

  const FHImage(this.path,
      {super.key, this.width, this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final url = ApiService.imageUrl(path);
    if (url.isEmpty) return _placeholder(width, height);
    return CachedNetworkImage(
      imageUrl: url, width: width, height: height, fit: fit,
      placeholder: (_, __) => _shimmer(width, height),
      errorWidget:  (_, __, ___) => _placeholder(width, height),
    );
  }

  Widget _shimmer(double? w, double? h) => Shimmer.fromColors(
    baseColor: AppColors.surface, highlightColor: Colors.white10,
    child: Container(width: w, height: h, color: AppColors.surface),
  );

  Widget _placeholder(double? w, double? h) => Container(
    width: w, height: h, color: AppColors.surface,
    child: const Icon(Icons.image_not_supported_outlined,
        color: Colors.white24, size: 36),
  );
}

// ─── Design Card ──────────────────────────────────────────────────────────────
class DesignCard extends StatelessWidget {
  final Design design;
  final VoidCallback? onTap;
  final VoidCallback? onCustomize;

  const DesignCard(this.design,
      {super.key, this.onTap, this.onCustomize});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: FHImage(design.imageURL, fit: BoxFit.cover)),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(design.title,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (design.price != null) ...[
                    const SizedBox(height: 2),
                    Text('GH₵ ${design.price!.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: AppColors.secondary, fontSize: 12)),
                  ],
                  if (design.isCustomizable && onCustomize != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onCustomize,
                        style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8)),
                        child: const Text('Customize',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(status,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}

// ─── Loading Button ───────────────────────────────────────────────────────────
class LoadingButton extends StatelessWidget {
  final bool isLoading;
  final String label;
  final VoidCallback? onPressed;

  const LoadingButton(
      {super.key, required this.isLoading, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(
                    color: Colors.black, strokeWidth: 2.5))
            : Text(label),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;

  const EmptyState(
      {super.key, required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 64, color: Colors.white12),
        const SizedBox(height: 16),
        Text(title,
            style: const TextStyle(
                color: Colors.white54, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white30, fontSize: 13)),
      ]),
    );
  }
}
