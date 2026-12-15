import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_scaffold.dart';

/// Demo push target for Phase D (b)/(c) — exercises `AppScaffold`'s
/// scroll-aware top bar + large title + subtitle, `BackButtonLabel` (or the
/// modal X, via [isModal]), and a `StickyFooter` save button.
class UiKitDemoPage extends StatelessWidget {
  const UiKitDemoPage({super.key, this.isModal = false});

  final bool isModal;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: isModal ? 'Demo modal' : 'Demo page',
      isModal: isModal,
      largeTitle: Text(isModal ? 'Demo modal' : 'Demo page', style: AppText.largeTitle(context)),
      subtitle: 'Scroll down to see the bar blur in and the title fade in — this is the real AppScaffold, not a mockup.',
      sticky: AppButton(label: 'Save (sticky footer)', block: true, onPressed: () => Navigator.of(context).pop()),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          sliver: SliverList.list(
            children: List.generate(
              20,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(child: Text('Scroll content row ${i + 1}', style: AppText.body(context))),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
