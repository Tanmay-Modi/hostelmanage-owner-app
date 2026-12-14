import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Branded header used by every auth screen (login, register, OTP verify) —
/// matches the design prototype's `.auth-bg`: the plain page background
/// decorated with two soft blurred "orb" radial gradients (not a solid
/// gradient bar), with dark text instead of white-on-blue.
class AuthHeroHeader extends StatelessWidget {
  const AuthHeroHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.compact = false,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.background,
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -60,
            child: _Orb(size: 220, color: const Color(0x6AF2956A)),
          ),
          Positioned(
            left: -60,
            top: 90,
            child: _Orb(size: 170, color: const Color(0x40EFA43A)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, showBack ? AppSpacing.md : AppSpacing.xl, AppSpacing.lg, compact ? AppSpacing.lg : AppSpacing.xl),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showBack)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                        style: IconButton.styleFrom(backgroundColor: AppColors.surface.withValues(alpha: 0.7)),
                      ),
                    ),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFE2733C), AppColors.primary],
                          ),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text('H', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hostel Manage', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 16)),
                          Text(
                            'HOSTEL MANAGEMENT CLOUD',
                            style: TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 20 : 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (!compact && subtitle != null) ...[
                    const SizedBox(height: 6),
                    Text(subtitle!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
        ),
      ),
    );
  }
}

