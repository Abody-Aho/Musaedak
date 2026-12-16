import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class ActiveOrderTrackingView extends StatelessWidget {
  const ActiveOrderTrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'متابعة الطلب',
      description: 'رمز الوصول ومراجعة فاتورة التنفيذ المفصلة',
      icon: Icons.track_changes_rounded,
    );
  }
}
