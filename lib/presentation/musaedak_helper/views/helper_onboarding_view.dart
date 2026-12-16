import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class HelperOnboardingView extends StatelessWidget {
  const HelperOnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'انضمام مساعد جديد',
      description: 'التسجيل بالبطاقة الشخصية والتزكية المهنية',
      icon: Icons.badge_rounded,
    );
  }
}
