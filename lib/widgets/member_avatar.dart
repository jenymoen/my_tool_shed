import 'package:flutter/material.dart';

/// Cross-platform circular avatar that renders remote user photos cleanly on
/// Flutter Web (avoiding CanvasKit fetch CORS failures) as well as native platforms.
class MemberAvatar extends StatelessWidget {
  final String? photoUrl;
  final String? fallbackInitial;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const MemberAvatar({
    super.key,
    required this.photoUrl,
    this.fallbackInitial,
    this.radius = 20,
    this.backgroundColor,
    this.foregroundColor,
  });

  Widget _buildFallback(BuildContext context) {
    final bg =
        backgroundColor ?? Theme.of(context).colorScheme.primaryContainer;
    final fg =
        foregroundColor ?? Theme.of(context).colorScheme.onPrimaryContainer;
    final initial = fallbackInitial?.trim();

    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      foregroundColor: fg,
      child: (initial != null && initial.isNotEmpty)
          ? Text(
              initial[0].toUpperCase(),
              style: TextStyle(
                fontSize: radius * 0.85,
                fontWeight: FontWeight.bold,
                color: fg,
              ),
            )
          : Icon(Icons.person, size: radius * 1.1, color: fg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = photoUrl?.trim();
    if (url == null ||
        url.isEmpty ||
        (!url.startsWith('http://') && !url.startsWith('https://'))) {
      return _buildFallback(context);
    }

    final diameter = radius * 2;
    return SizedBox(
      width: diameter,
      height: diameter,
      child: ClipOval(
        child: Image.network(
          url,
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
          errorBuilder: (context, error, stackTrace) => _buildFallback(context),
        ),
      ),
    );
  }
}
