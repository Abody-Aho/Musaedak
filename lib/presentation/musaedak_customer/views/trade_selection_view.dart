import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class TradeSelectionView extends StatelessWidget {
  const TradeSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'اختيار التخصص',
      description: 'اختيار التخصص والعطل والموقع في صنعاء',
      icon: Icons.handyman_rounded,
    );
  }
}
