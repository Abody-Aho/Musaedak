import 'package:flutter/material.dart';

import '../../../core/widgets/step_placeholder_view.dart';

/// TODO(step-2): استبدال الشاشة المؤقتة بالتنفيذ الفعلي.
class JaibHomeView extends StatelessWidget {
  const JaibHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return const StepPlaceholderView(
      title: 'محفظة جيب',
      description: 'الشاشة الرئيسية للمحفظة مع الرصيد والضمان وقسم مساعدك',
      icon: Icons.account_balance_wallet_rounded,
    );
  }
}
