import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../controllers/customer_order_controller.dart';

/// المرحلة الأولى من الضمان: دفع وحجز رسوم المعاينة الثابتة (2,500 ريال).
class InspectionEscrowView extends GetView<CustomerOrderController> {
  const InspectionEscrowView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('حجز رسوم المعاينة (الضمان)'),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: Center(child: RoleSwitcherPill()),
          ),
        ],
      ),
      body: Obx(() {
        final ranked = controller.selectedHelper.value;
        final wallet = controller.customerWallet.value;
        if (ranked == null) {
          return const Center(child: Text('يرجى اختيار مساعد أولاً'));
        }
        final helper = ranked.helper;
        final balance =
            wallet?.availableBalance ?? AppConstants.initialCustomerBalance;
        final canAfford = balance >= AppConstants.inspectionFee;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          children: [
            // ── بطاقة المرحلة الأولى ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: AppColors.promoBannerGradient,
                borderRadius: BorderRadius.circular(AppRadius.hero),
                border: Border.all(
                  color: AppColors.escrowAmber.withValues(alpha: 0.55),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.shield_rounded,
                        color: AppColors.escrowAmber,
                        size: 26,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'المرحلة 1 من 2 — ضمان جيب (Escrow)',
                        style: text.titleMedium?.copyWith(
                          color: AppColors.escrowAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'تُخصم رسوم المعاينة (${Formatters.currency(AppConstants.inspectionFee)}) وتُحفظ في الضمان، ولا تُسلّم للمساعد إلا بعد وصوله وتزويدك له برمز الوصول (Arrival OTP).',
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── ملخص الطلب والمساعد ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ملخص الطلب', style: text.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  _SummaryRow('المساعد المختار', helper.fullName),
                  _SummaryRow('التزكية المهنية', helper.endorsement.source),
                  _SummaryRow('التخصص', helper.trade.labelAr),
                  _SummaryRow('الحي في صنعاء', controller.selectedDistrict.value),
                  _SummaryRow('العطل', controller.issueTextController.text.trim()),
                  _SummaryRow(
                    'رقم المساعد حالياً',
                    '${helper.maskedPhone} (يُكشف فوراً بعد الحجز)',
                    valueColor: AppColors.escrowAmber,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── ملخص الدفع من محفظة جيب ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تفاصيل الدفع من محفظة جيب', style: text.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  _SummaryRow(
                    'رصيدك المتاح في جيب',
                    Formatters.currency(balance),
                    valueColor: canAfford ? AppColors.success : AppColors.error,
                  ),
                  _SummaryRow(
                    'رسوم المعاينة الثابتة',
                    Formatters.currency(AppConstants.inspectionFee),
                    valueColor: AppColors.textPrimary,
                  ),
                  const Divider(height: 20),
                  _SummaryRow(
                    'الرصيد المتاح بعد الحجز',
                    Formatters.currency(balance - AppConstants.inspectionFee),
                    valueColor: AppColors.textSecondary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── ضمان الاسترجاع التلقائي ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: BorderRadius.circular(AppRadius.tile),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.replay_circle_filled_rounded,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'في حال لم يقبل المساعد الطلب خلال 5 دقائق أو ألغيت قبل وصوله، يُعاد المبلغ لمحفظتك فوراً.',
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            ElevatedButton.icon(
              onPressed: (!canAfford || controller.isSubmitting.value)
                  ? null
                  : controller.confirmAndPayInspectionFee,
              icon: controller.isSubmitting.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.lock_rounded),
              label: Text(
                'دفع وحجز رسوم المعاينة (${Formatters.currency(AppConstants.inspectionFee, short: true)})',
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: text.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: text.bodyMedium?.copyWith(
                color: valueColor ?? AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
