import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class HelperOrdersView extends StatelessWidget {
  const HelperOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'الطلبات الواردة',
      description: 'استقبال الطلبات وقبولها خلال 5 دقائق',
      icon: Icons.inbox_rounded,
    );
  }
}
