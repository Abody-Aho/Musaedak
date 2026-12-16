import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class HelperInvoiceBuilderView extends StatelessWidget {
  const HelperInvoiceBuilderView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'الفاتورة المفصلة',
      description: 'إدخال رمز الوصول وإرسال فاتورة أجرة اليد وقطع الغيار',
      icon: Icons.receipt_long_rounded,
    );
  }
}
