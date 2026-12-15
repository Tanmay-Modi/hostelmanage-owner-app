import 'package:flutter/material.dart';

/// 8 rotating pastel background/foreground pairs (spec A4) — assigned per
/// person by a stable hash of their name, so every tenant/staff member gets a
/// consistent distinct color across the app without needing a photo.
const _avatarPalettesLight = <(Color, Color)>[
  (Color(0xFFFCE3D3), Color(0xFF8F3714)),
  (Color(0xFFE2EEF6), Color(0xFF2F5A7D)),
  (Color(0xFFDFF1E6), Color(0xFF1E6B44)),
  (Color(0xFFFFEBC7), Color(0xFF86500F)),
  (Color(0xFFF9E1E7), Color(0xFF8C2F47)),
  (Color(0xFFEEE3F4), Color(0xFF6A3A7E)),
  (Color(0xFFDDF1EE), Color(0xFF1E6660)),
  (Color(0xFFF6E6DA), Color(0xFF7A4A2A)),
];

const _avatarPalettesDark = <(Color, Color)>[
  (Color(0xFF5A2E1B), Color(0xFFFCE3D3)),
  (Color(0xFF23415A), Color(0xFFE2EEF6)),
  (Color(0xFF1D4A33), Color(0xFFDFF1E6)),
  (Color(0xFF5A3E12), Color(0xFFFFEBC7)),
  (Color(0xFF5A2333), Color(0xFFF9E1E7)),
  (Color(0xFF45284F), Color(0xFFEEE3F4)),
  (Color(0xFF1D4A46), Color(0xFFDDF1EE)),
  (Color(0xFF4F3322), Color(0xFFF6E6DA)),
];

/// Circular initials avatar — used instead of a generic person icon wherever
/// a tenant/staff/person row doesn't have a photo.
class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, required this.name, this.size = 42});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palettes = Theme.of(context).brightness == Brightness.dark ? _avatarPalettesDark : _avatarPalettesLight;
    final palette = palettes[name.hashCode.abs() % palettes.length];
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
