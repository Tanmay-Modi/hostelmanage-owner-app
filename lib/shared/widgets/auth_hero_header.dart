import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Branded gradient header used by every auth screen (login, register, OTP
/// verify) — mirrors the web login page's blue-gradient brand panel
/// (`templates/admin/login.html.twig`'s `.panel-left`), condensed into a
/// single top band since a phone has no room for the web's side-by-side
/// split layout.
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
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, showBack ? AppSpacing.md : AppSpacing.xl, AppSpacing.lg, compact ? AppSpacing.xl : AppSpacing.xl * 1.5),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), AppColors.primary, Color(0xFF3B82F6)],
        ),
      ),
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
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.12)),
                ),
              ),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.md)),
                  alignment: Alignment.center,
                  child: const Text('H', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 20)),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hostel Manage', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                    Text(
                      'HOSTEL MANAGEMENT CLOUD',
                      style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                    ),
                  ],
                ),
              ],
            ),
            if (!compact) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: const TextStyle(color: Colors.white70, fontSize: 13.5)),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
