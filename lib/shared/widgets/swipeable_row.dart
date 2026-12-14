import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class SwipeableAction {
  const SwipeableAction({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
}

/// Thin wrapper over [Slidable] — a list row that reveals colored action
/// buttons on left-swipe instead of a kebab menu or inline icon buttons.
/// [itemKey] must be stable and unique per row (e.g. the entity's id) so
/// Slidable can track each row's open/closed state independently.
class SwipeableRow extends StatelessWidget {
  const SwipeableRow({super.key, required this.itemKey, required this.actions, required this.child});

  final String itemKey;
  final List<SwipeableAction> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(itemKey),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.24 * actions.length,
        children: [
          for (final action in actions)
            SlidableAction(
              onPressed: (_) => action.onTap(),
              backgroundColor: action.color,
              foregroundColor: Colors.white,
              icon: action.icon,
              label: action.label,
            ),
        ],
      ),
      child: child,
    );
  }
}
