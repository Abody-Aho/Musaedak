import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class CompletionWarrantyView extends StatelessWidget {
  const CompletionWarrantyView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'التسليم والضمان',
      description: 'رمز التسليم والتقييم وضمان 7 أيام',
      icon: Icons.verified_user_rounded,
    );
  }
}
