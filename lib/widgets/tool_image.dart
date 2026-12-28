import 'package:flutter/material.dart';

/// Cross-platform tool image widget that renders Firebase Storage URLs cleanly
/// on Flutter Web (bypassing CanvasKit fetch CORS blocks via HTML `<img>`) as
/// well as on Windows, Android, and iOS.
class ToolImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double placeholderIconSize;
  final IconData placeholderIcon;
  final bool showPlaceholderBackground;

  const ToolImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderIconSize = 40,
    this.placeholderIcon = Icons.construction,
    this.showPlaceholderBackground = false,
  });

  static String? _normalizeUrl(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('gs://')) {
      return 'https://storage.googleapis.com/${trimmed.substring(5)}';
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return null;
  }

  Widget _buildPlaceholder(BuildContext context) {
    final icon = Icon(
      placeholderIcon,
      size: placeholderIconSize,
      color: showPlaceholderBackground
          ? Theme.of(context).colorScheme.primary
          : null,
    );

    if (!showPlaceholderBackground) {
      return SizedBox(
        width: width,
        height: height,
        child: Center(child: icon),
      );
    }

    return Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(child: icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = _normalizeUrl(imageUrl);
    if (resolvedUrl == null) {
      return _buildPlaceholder(context);
    }

    Widget image = Image.network(
      resolvedUrl,
      width: width,
      height: height,
      fit: fit,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: showPlaceholderBackground
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : null,
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder(context);
      },
    );

    if (borderRadius != null) {
      image = ClipRRect(
        borderRadius: borderRadius!,
        child: image,
      );
    }

    if (width != null || height != null) {
      return SizedBox(
        width: width,
        height: height,
        child: image,
      );
    }

    return image;
  }
}
