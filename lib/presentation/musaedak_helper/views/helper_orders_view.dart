import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/app_role_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../../../domain/entities/service_order.dart';
import '../../../routes/app_pages.dart';
import '../controllers/helper_dashboard_controller.dart';

/// لوحة طلبات المساعد (الفني):
/// - بطاقة محفظة الفني الحية + شارة الموثوقية أو فترة التجربة
/// - تبديل الفني النشط بسهولة أثناء العرض
/// - استقبال الطلبات الواردة وقبولها خلال 5 دقائق
/// - إدارة الطلبات الجارية والمكتملة
class HelperOrdersView extends GetView<HelperDashboardController> {
  const HelperOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final roleCtrl = Get.find<AppRoleController>();

    return Scaffold(
      drawer: const RoleSwitcherDrawer(),
      appBar: AppBar(
        title: const Text('لوحة المساعد (الفني)'),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: Center(child: RoleSwitcherPill()),
          ),
        ],
      ),
      body: Obx(() {
        final helper = controller.currentHelper.value;
        final wallet = controller.helperWallet.value;
        final incoming = controller.incomingOrders;
        final active = controller.activeOrders;
        final completed = controller.completedOrders;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          children: [
            // ── بطاقة الفني ومحفظته الحية ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF103F3B), Color(0xFF162A2C)],
                ),
                borderRadius: BorderRadius.circular(AppRadius.hero),
                border: Border.all(
                  color: AppColors.helperModeAccent.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.helperModeSoft,
                        child: Icon(
                          Icons.engineering_rounded,
                          color: AppColors.helperModeAccent,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              helper?.fullName ?? 'جاري التحميل...',
                              style: text.titleMedium,
                            ),
                            Text(
                              helper != null
                                  ? '${helper.trade.labelAr} • ${helper.district}'
                                  : '',
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (helper != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: (helper.isTrusted
                                    ? AppColors.success
                                    : AppColors.info)
                                .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            helper.isTrusted
                                ? AppConstants.trustedBadgeText
                                : 'فترة تجربة (${helper.completedProbationOrders}/${AppConstants.probationOrdersCount})',
                            style: text.bodySmall?.copyWith(
                              color: helper.isTrusted
                                  ? AppColors.success
                                  : AppColors.info,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'أرباحك المتاحة في محفظة جيب',
                            style: text.bodySmall,
                          ),
                          Text(
                            Formatters.currency(wallet?.availableBalance ?? 0),
                            style: text.headlineSmall?.copyWith(
                              color: AppColors.helperModeAccent,
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () => _showHelperPicker(context, roleCtrl),
                        icon: const Icon(
                          Icons.switch_account_rounded,
                          color: AppColors.textPrimary,
                          size: 18,
                        ),
                        label: const Text(
                          'تبديل الفني',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── زر تسجيل فني جديد ──
            OutlinedButton.icon(
              onPressed: () => Get.toNamed(Routes.helperOnboarding),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.helperModeAccent),
                foregroundColor: AppColors.helperModeAccent,
              ),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('تسجيل عامل / مساعد جديد (Onboarding)'),
            ),

            const SizedBox(height: AppSpacing.xl),

            // ── الطلبات الواردة (بانتظار القبول خلال 5 دقائق) ──
            Text(
              'الطلبات الواردة (${incoming.length})',
              style: text.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (incoming.isEmpty)
              _EmptyCard(
                message:
                    'لا توجد طلبات واردة حالياً لهذا المساعد.\nأرسل طلباً من "وضع العميل" ثم عد هنا لقبوله فوراً.',
                actionLabel: 'الانتقال لوضع العميل',
                onAction: () => roleCtrl.switchToCustomer(),
              )
            else
              ...incoming.map(
                (o) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _IncomingOrderCard(
                    order: o,
                    isSubmitting: controller.isSubmitting.value,
                    onAccept: () => controller.acceptOrder(o.id),
                  ),
                ),
              ),

            const SizedBox(height: AppSpacing.lg),

            // ── الطلبات الجارية ──
            Text('الطلبات الجارية (${active.length})', style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (active.isEmpty)
              const _EmptyCard(message: 'لا توجد طلبات جارية حالياً')
            else
              ...active.map(
                (o) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _ActiveHelperOrderCard(
                    order: o,
                    onOpen: () => controller.openOrderWorkspace(o.id),
                  ),
                ),
              ),

            if (completed.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                'الطلبات المكتملة (${completed.length})',
                style: text.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              ...completed.map(
                (o) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.tile),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${o.id} • ${o.customerName}',
                                  style: text.titleSmall),
                              Text(
                                '${o.issueDescription} (${o.district})',
                                style: text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (o.invoice != null)
                          Text(
                            '+${Formatters.amount(o.inspectionFee + o.invoice!.helperPayout)} ر.ي',
                            style: text.titleSmall?.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  void _showHelperPicker(BuildContext context, AppRoleController roleCtrl) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'اختر حساب المساعد للعرض الحي',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ...roleCtrl.helpers.map(
            (h) => ListTile(
              title: Text(h.fullName),
              subtitle: Text('${h.trade.shortLabelAr} • ${h.district}'),
              trailing: h.id == roleCtrl.activeHelperId.value
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.helperModeAccent,
                    )
                  : null,
              onTap: () {
                controller.switchActiveHelper(h.id);
                Get.back<void>();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomingOrderCard extends StatelessWidget {
  const _IncomingOrderCard({
    required this.order,
    required this.isSubmitting,
    required this.onAccept,
  });

  final ServiceOrder order;
  final bool isSubmitting;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rem = order.acceptanceDeadline.difference(DateTime.now());
    final mins = rem.isNegative ? 0 : rem.inMinutes;
    final secs = rem.isNegative ? 0 : rem.inSeconds % 60;

    final isWarranty = order.isWarrantyVisit;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isWarranty ? AppColors.info : AppColors.escrowAmber,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isWarranty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.infoSoft,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.info.withValues(alpha: 0.7)),
              ),
              child: Text(
                'زيارة ضمان مجانية (ضمن فترة الـ 7 أيام) • 0 ر.ي',
                style: text.bodySmall?.copyWith(
                  color: AppColors.info,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isWarranty
                      ? 'زيارة ضمان ${order.id}'
                      : 'طلب جديد ${order.id}',
                  style: text.titleMedium,
                ),
              ),
              if (!isWarranty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.escrowAmberSoft,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'مهلة القبول: $mins:${secs.toString().padLeft(2, '0')}',
                    style: text.bodySmall?.copyWith(
                      color: AppColors.escrowAmber,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('العميل: ${order.customerName} • ${order.district}',
              style: text.bodyMedium),
          Text('العطل: ${order.issueDescription}', style: text.bodySmall),
          const SizedBox(height: 6),
          Text(
            isWarranty
                ? 'التكلفة: 0 ريال يمني (تغطية ضمان الصيانة المجاني)'
                : 'رسوم المعاينة المحجوزة في الضمان: ${Formatters.currency(order.inspectionFee)}',
            style: text.bodySmall?.copyWith(
              color: isWarranty ? AppColors.info : AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: isSubmitting ? null : onAccept,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isWarranty ? AppColors.info : AppColors.helperModeAccent,
              foregroundColor: Colors.black,
            ),
            icon: const Icon(Icons.check_rounded),
            label: Text(
              isWarranty
                  ? 'قبول زيارة الضمان المجانية'
                  : 'قبول الطلب والتوجه للموقع',
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveHelperOrderCard extends StatelessWidget {
  const _ActiveHelperOrderCard({
    required this.order,
    required this.onOpen,
  });

  final ServiceOrder order;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: AppColors.helperModeAccent.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${order.id} • ${order.customerName}',
                      style: text.titleSmall),
                  const SizedBox(height: 2),
                  Text('${order.district} • ${order.issueDescription}',
                      style: text.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    _nextStepLabel(order.status),
                    style: text.bodySmall?.copyWith(
                      color: AppColors.helperModeAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded,
                color: AppColors.helperModeAccent),
          ],
        ),
      ),
    );
  }

  String _nextStepLabel(OrderStatus s) => switch (s) {
        OrderStatus.accepted => 'الخطوة التالية: إدخال Arrival OTP',
        OrderStatus.arrived => 'الخطوة التالية: إنشاء وإرسال الفاتورة المفصلة',
        OrderStatus.invoiceSubmitted => 'بانتظار اعتماد العميل للفاتورة',
        OrderStatus.inProgress => 'الخطوة التالية: إدخال Completion OTP',
        _ => s.labelAr,
      };
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
