import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum ToneTileSize { sm, md, lg }

/// Circular tone-colored icon chip (spec section 4) — default 42px (sm 36,
/// lg 52), icon sized 19/17/24 respectively. Reads its (bg, fg) pair from
/// [AppTone] via `appToneColors`.
class ToneTile extends StatelessWidget {
  const ToneTile({super.key, required this.icon, required this.tone, this.size = ToneTileSize.md});

  final Widget icon;
  final AppTone tone;
  final ToneTileSize size;

  double get _diameter => switch (size) { ToneTileSize.sm => 36, ToneTileSize.md => 42, ToneTileSize.lg => 52 };
  double get _iconSize => switch (size) { ToneTileSize.sm => 17, ToneTileSize.md => 19, ToneTileSize.lg => 24 };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = appToneColors(context, tone);
    return Container(
      width: _diameter,
      height: _diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: IconTheme(data: IconThemeData(color: fg, size: _iconSize), child: icon),
    );
  }
}
