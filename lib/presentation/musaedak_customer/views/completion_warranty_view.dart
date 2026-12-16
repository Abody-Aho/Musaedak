import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../../../domain/entities/service_order.dart';
import '../../../routes/app_pages.dart';
import '../controllers/customer_order_controller.dart';

/// شاشة إتمام التسليم والتقييم وضمان الصيانة المجاني لمدة 7 أيام.
class CompletionWarrantyView extends GetView<CustomerOrderController> {
  const CompletionWarrantyView({super.key});

  @override
  Widget build(BuildContext context) {
    final argOrderId = Get.arguments as String?;
    if (argOrderId != null) {
      controller.openOrder(argOrderId);
    }
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإيصال وضمان 7 أيام'),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: Center(child: RoleSwitcherPill()),
          ),
        ],
      ),
      body: Obx(() {
        final order = controller.currentOrder;
        if (order == null || order.status != OrderStatus.completed) {
          return const Center(child: Text('لا يوجد طلب مكتمل للعرض'));
        }

        final now = DateTime.now();
        final warrantyActive = order.isWarrantyActive(now);
        final remaining = order.warrantyRemaining(now);
        final invoice = order.invoice;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          children: [
            // ── بطاقة النجاح ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: BorderRadius.circular(AppRadius.hero),
                border: Border.all(color: AppColors.success),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 48,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('تم إتمام التسليم وتحرير الدفع', style: text.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'طلب ${order.id} • ${order.trade.labelAr} • ${order.helperName}',
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── بطاقة ضمان الصيانة المجاني لمدة 7 أيام ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.hero),
                border: Border.all(
                  color: warrantyActive
                      ? AppColors.escrowAmber
                      : AppColors.outlineMuted,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        color: AppColors.escrowAmber,
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'ضمان صيانة مجاني لمدة ${AppConstants.warrantyDays} أيام',
                          style: text.titleMedium?.copyWith(
                            color: AppColors.escrowAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    warrantyActive
                        ? 'الضمان سارٍ حتى ${Formatters.date(order.warrantyExpiresAt!)} (متبقٍ ${remaining.inDays} يوم و ${remaining.inHours % 24} ساعة).'
                        : 'انتهت فترة الضمان المجاني لهذا الطلب.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (order.warrantyTickets.isNotEmpty) ...[
                    ...order.warrantyTickets.map(
                      (t) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(AppRadius.tile),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'تذكرة ${t.id}',
                                  style: text.titleSmall,
                                ),
                                Text(
                                  t.status.labelAr,
                                  style: text.bodySmall?.copyWith(
                                    color: AppColors.escrowAmber,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(t.description, style: text.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (warrantyActive && !order.hasOpenWarrantyTicket)
                    OutlinedButton.icon(
                      onPressed: () => _showWarrantyDialog(context, order.id),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.escrowAmber),
                        foregroundColor: AppColors.escrowAmber,
                      ),
                      icon: const Icon(Icons.support_agent_rounded),
                      label: const Text('فتح تذكرة ضمان'),
                    ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── إيصال الدفع وتوزيع المستحقات ──
            if (invoice != null)
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ملخص الفاتورة والتسوية', style: text.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    _ReceiptRow(
                      'رسوم المعاينة (المرحلة 1)',
                      Formatters.currency(order.inspectionFee, short: true),
                    ),
                    _ReceiptRow(
                      'أجرة اليد (المصنعية)',
                      Formatters.currency(invoice.laborAmount, short: true),
                    ),
                    _ReceiptRow(
                      'قطع الغيار (معفاة من العمولة 0%)',
                      Formatters.currency(invoice.sparePartsTotal, short: true),
                    ),
                    const Divider(height: 18),
                    _ReceiptRow(
                      'الإجمالي المدفوع من محفظتك',
                      Formatters.currency(order.customerGrandTotal),
                      bold: true,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'صافي ما وصل للمساعد: ${Formatters.currency(order.inspectionFee + invoice.helperPayout, short: true)} • '
                      'عمولة المنصة (10% من أجرة اليد): ${Formatters.currency(invoice.commission.totalCommission, short: true)}',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),

            const SizedBox(height: AppSpacing.lg),

            // ── تقييم المساعد ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: order.customerRating != null
                  ? Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppColors.escrowAmber),
                        const SizedBox(width: 8),
                        Text(
                          'تقييمك للطلب: ${order.customerRating} / 5 نجوم',
                          style: text.titleSmall,
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('قيّم تجربة المساعد', style: text.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (i) {
                            final star = i + 1;
                            final selected =
                                star <= controller.selectedStars.value;
                            return IconButton(
                              onPressed: () =>
                                  controller.selectedStars.value = star,
                              icon: Icon(
                                selected
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: AppColors.escrowAmber,
                                size: 34,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: controller.reviewTextController,
                          decoration: const InputDecoration(
                            labelText: 'ملاحظاتك (اختياري)',
                            hintText: 'مثال: التزم بالموعد وأنجز العمل بإتقان',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ElevatedButton(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : () => controller.submitRating(order.id),
                          child: const Text('إرسال التقييم'),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: AppSpacing.lg),

            OutlinedButton.icon(
              onPressed: () => Get.offAllNamed(Routes.jaibHome),
              icon: const Icon(Icons.home_outlined),
              label: const Text('العودة إلى رئيسية محفظة جيب'),
            ),
          ],
        );
      }),
    );
  }

  void _showWarrantyDialog(BuildContext context, String orderId) {
    final descCtrl = TextEditingController();
    Get.dialog<void>(
      AlertDialog(
        title: const Text('فتح تذكرة ضمان صيانة مجانية'),
        content: TextField(
          controller: descCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'وصف المشكلة',
            hintText: 'اشرح العطل الذي ظهر خلال فترة الضمان (7 أيام)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<void>(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = descCtrl.text.trim();
              if (text.isEmpty) return;
              Get.back<void>();
              controller.openWarrantyTicket(orderId, text);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 42)),
            child: const Text('فتح التذكرة'),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: bold ? text.titleSmall : text.bodySmall),
          Text(
            value,
            style: (bold ? text.titleSmall : text.bodyMedium)?.copyWith(
              color: bold ? AppColors.success : AppColors.textPrimary,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
