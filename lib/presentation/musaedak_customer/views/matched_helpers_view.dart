import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class MatchedHelpersView extends StatelessWidget {
  const MatchedHelpersView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'أفضل المساعدين',
      description: 'أفضل 3-5 فنيين مرتبين بخوارزمية الترتيب',
      icon: Icons.groups_rounded,
    );
  }
}
