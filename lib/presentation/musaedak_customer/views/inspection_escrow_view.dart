import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class InspectionEscrowView extends StatelessWidget {
  const InspectionEscrowView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'رسوم المعاينة',
      description: 'دفع وحجز رسوم المعاينة في الضمان',
      icon: Icons.lock_rounded,
    );
  }
}
