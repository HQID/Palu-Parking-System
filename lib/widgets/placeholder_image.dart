import 'dart:io';
import 'package:flutter/material.dart';

/// Replaces all NetworkImage / Image.network calls with offline icon-based placeholders
/// or renders a local file if the user captured it from the camera/gallery.
class PlaceholderImage extends StatelessWidget {
  final double width;
  final double height;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double iconSize;
  final double borderRadius;
  final String? label;
  final String? filePath; // Local file path from camera/gallery or network image URL

  const PlaceholderImage({
    super.key,
    this.width = 100,
    this.height = 100,
    this.icon = Icons.image_rounded,
    this.backgroundColor = const Color(0xFFF1F3F9),
    this.iconColor = Colors.grey,
    this.iconSize = 32,
    this.borderRadius = 8,
    this.label,
    this.filePath,
  });

  /// Placeholder for violation report photos
  factory PlaceholderImage.report({
    double width = 100,
    double height = 100,
    double borderRadius = 8,
    String? filePath,
  }) {
    return PlaceholderImage(
      width: width,
      height: height,
      icon: Icons.report_problem_rounded,
      backgroundColor: const Color(0xFFFEE2E2), // Light red background
      iconColor: Colors.red.shade700,
      borderRadius: borderRadius,
      filePath: filePath,
    );
  }

  /// Placeholder for officer evidence photos
  factory PlaceholderImage.evidence({
    double width = 180,
    double height = 100,
    double borderRadius = 8,
    String? filePath,
  }) {
    return PlaceholderImage(
      width: width,
      height: height,
      icon: Icons.verified_user_rounded,
      backgroundColor: const Color(0xFFD1FAE5), // Light green background
      iconColor: Colors.green.shade700,
      borderRadius: borderRadius,
      filePath: filePath,
    );
  }

  /// Placeholder for jukir avatar
  factory PlaceholderImage.avatar({double size = 50}) {
    return PlaceholderImage(
      width: size,
      height: size,
      icon: Icons.person_rounded,
      backgroundColor: const Color(0xFFF1F3F9),
      iconColor: Colors.orange.shade700,
      iconSize: size * 0.5,
      borderRadius: size,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (filePath != null && filePath!.isNotEmpty) {
      try {
        // Check if the file path is a network URL
        if (filePath!.startsWith('http://') || filePath!.startsWith('https://')) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Image.network(
              filePath!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => _buildPlaceholder(),
            ),
          );
        }

        // Otherwise treat as local file path
        final file = File(filePath!);
        if (file.existsSync()) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Image.file(
              file,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => _buildPlaceholder(),
            ),
          );
        }
      } catch (_) {
        // Fall back to placeholder if file checks fail
      }
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: iconSize),
          if (label != null) ...[
            const SizedBox(height: 4),
            Text(
              label!,
              style: TextStyle(color: iconColor, fontSize: 8, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// CircleAvatar replacement that doesn't use NetworkImage
class PlaceholderAvatar extends StatelessWidget {
  final double radius;
  final String name;
  final Color backgroundColor;

  const PlaceholderAvatar({
    super.key,
    this.radius = 24,
    required this.name,
    this.backgroundColor = Colors.blueAccent,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.7,
        ),
      ),
    );
  }
}
