import 'package:flutter/material.dart';

/// 8 rotating pastel background/foreground pairs — assigned per-person by a
/// stable hash of their name/id, so every tenant/staff member gets a
/// consistent distinct color across the app without needing a photo.
const _avatarPalettes = <(Color, Color)>[
  (Color(0xFFE6F0F7), Color(0xFF2F6690)), // blue
  (Color(0xFFE3F4EA), Color(0xFF1E7149)), // green
  (Color(0xFFFFF3D6), Color(0xFF9A520A)), // amber
  (Color(0xFFFDEBE8), Color(0xFFB42318)), // red
  (Color(0xFFF1E9F6), Color(0xFF7F3F70)), // violet
  (Color(0xFFE2F3F1), Color(0xFF1F6F69)), // teal
  (Color(0xFFFFE9DA), Color(0xFF8F3714)), // peach
  (Color(0xFFFBE7EC), Color(0xFF9A3B52)), // blush
];

/// Circular initials avatar — used instead of a generic person icon wherever
/// a tenant/staff/person row doesn't have a photo.
class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, required this.name, this.size = 42});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = _avatarPalettes[name.hashCode.abs() % _avatarPalettes.length];
    final initials = _initialsOf(name);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: palette.$1, shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(color: palette.$2, fontWeight: FontWeight.w800, fontSize: size * 0.36),
      ),
    );
  }

  static String _initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }
}
