import 'package:flutter/material.dart';

class CourseThumbnail extends StatelessWidget {
  final String? thumbnailUrl;
  final String thumbnailAsset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double fallbackIconSize;

  const CourseThumbnail({
    super.key,
    this.thumbnailUrl,
    this.thumbnailAsset = '',
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.menu_book_rounded,
    this.fallbackIconSize = 32,
  });

  @override
  Widget build(BuildContext context) {
    final url = thumbnailUrl?.trim() ?? '';
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    final asset = url.startsWith('assets/') ? url : thumbnailAsset;
    if (asset.isNotEmpty) {
      return Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    return _fallback();
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF3E7E8),
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        color: const Color(0xFF800E13),
        size: fallbackIconSize,
      ),
    );
  }
}
