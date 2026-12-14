import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// One of the 8 soft-tint/saturated-icon color pairings used throughout the
/// design prototype for icon chips, quick actions, and category coloring.
enum TileColor { indigo, blue, green, amber, red, violet, teal, slate }

class _TilePalette {
  const _TilePalette(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

const _tilePalettes = <TileColor, _TilePalette>{
  TileColor.indigo: _TilePalette(AppColors.lilac, AppColors.primaryDark),
  TileColor.blue: _TilePalette(AppColors.sky, AppColors.blue),
  TileColor.green: _TilePalette(AppColors.mint, AppColors.success),
  TileColor.amber: _TilePalette(AppColors.butter, AppColors.warning),
  TileColor.red: _TilePalette(AppColors.blush, AppColors.danger),
  TileColor.violet: _TilePalette(AppColors.violetSoft, AppColors.violet),
  TileColor.teal: _TilePalette(AppColors.tealSoft, AppColors.teal),
  TileColor.slate: _TilePalette(AppColors.sunken, AppColors.textSecondary),
};

/// A 42px circular icon chip — soft tint background + saturated icon color.
/// The single most-reused visual atom in the redesign: every list row
/// leading icon, quick action, and stat tile uses one instead of a bare
/// [Icon] floating on its own.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.tileColor = TileColor.indigo, this.size = 42})
      : color = null;

  /// Escape hatch for a caller that already has a specific [Color] (e.g. a
  /// per-status color) rather than one of the named [TileColor] variants.
  const IconTile.custom({super.key, required this.icon, required Color this.color, this.size = 42})
      : tileColor = null;

  final IconData icon;
  final TileColor? tileColor;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? _tilePalettes[tileColor]!.foreground;
    final bg = color != null ? color!.withValues(alpha: 0.12) : _tilePalettes[tileColor]!.background;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, color: fg, size: size * 0.48),
    );
  }
}
