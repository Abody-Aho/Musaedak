import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/trade_categories.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/trade_ui.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../../../routes/app_pages.dart';
import '../controllers/customer_order_controller.dart';

/// شاشة اختيار التخصص والعطل والحي في صنعاء (بوابة خدمة مساعدك).
class TradeSelectionView extends GetView<CustomerOrderController> {
  const TradeSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مساعدك — طلب خدمة'),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: Center(child: RoleSwitcherPill()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          AppSpacing.xxl,
        ),
        children: [
          // ── شريط الطلب النشط (إن وجد) ──
          Obx(() {
            final active = controller.activeOrders;
            if (active.isEmpty) return const SizedBox.shrink();
            final order = active.first;
            return Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.escrowAmberSoft,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(
                  color: AppColors.escrowAmber.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.pending_actions_rounded,
                    color: AppColors.escrowAmber,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'لديك طلب نشط (${order.id})',
                          style: text.titleSmall?.copyWith(
                            color: AppColors.escrowAmber,
                          ),
                        ),
                        Text(
                          '${order.trade.labelAr} • ${order.status.labelAr}',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      controller.openOrder(order.id);
                      Get.toNamed(
                        Routes.activeOrderTracking,
                        arguments: order.id,
                      );
                    },
                    child: const Text('متابعة'),
                  ),
                ],
              ),
            );
          }),

          // ── التخصصات الثلاثة ──
          Text('1. اختر التخصص المطلوب', style: text.titleMedium),
          const SizedBox(height: 4),
          Text(
            'المرحلة الأولى في أمانة العاصمة صنعاء — 3 تخصصات موثّقة',
            style: text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Obx(() {
            final selected = controller.selectedTrade.value;
            return Column(
              children: TradeCategory.values.map((trade) {
                final isSelected = trade == selected;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: InkWell(
                    onTap: () => controller.selectTrade(trade),
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.jaibRedSoft
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.jaibRed
                              : Colors.transparent,
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: trade.accentColor.withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.tile),
                            ),
                            child: Icon(
                              trade.icon,
                              color: trade.accentColor,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(trade.labelAr, style: text.titleMedium),
                                const SizedBox(height: 2),
                                Text(
                                  trade.descriptionAr,
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? AppColors.jaibRed
                                : AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          }),

          const SizedBox(height: AppSpacing.lg),

          // ── الحي في صنعاء ──
          Text('2. حدّد الحي / المديرية في صنعاء', style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Obx(() {
            final current = controller.selectedDistrict.value;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.sanaaDistricts.map((district) {
                final selected = district == current;
                return ChoiceChip(
                  label: Text(district),
                  selected: selected,
                  onSelected: (_) => controller.selectDistrict(district),
                );
              }).toList(),
            );
          }),

          const SizedBox(height: AppSpacing.lg),

          // ── وصف العطل ──
          Text('3. صف العطل بإيجاز', style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Obx(
            () => Wrap(
              spacing: 6,
              runSpacing: 6,
              children: controller.selectedTrade.value.commonIssues
                  .map(
                    (issue) => ActionChip(
                      label: Text(issue, style: text.bodySmall),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.outlineMuted),
                      onPressed: () => controller.pickQuickIssue(issue),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller.issueTextController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'تفاصيل العطل',
              hintText: 'مثال: البطاريات لا تشحن منذ الصباح والانفرتر يعطي إنذار',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller.addressTextController,
            decoration: const InputDecoration(
              labelText: 'أقرب معلم / العنوان التفصيلي (اختياري)',
              hintText: 'مثال: جوار جولة المصباحي - عمارة النور الدور الثاني',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ── توضيح رسوم المعاينة والضمان ──
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.success,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'رسوم المعاينة الثابتة ${Formatters.currency(AppConstants.inspectionFee, short: true)} تُحجز في الضمان ولا تُسلَّم للمساعد إلا بعد وصوله وتأكيد Arrival OTP.',
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          Obx(
            () => ElevatedButton.icon(
              onPressed:
                  controller.isLoadingHelpers.value ? null : controller.searchHelpers,
              icon: controller.isLoadingHelpers.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.search_rounded),
              label: const Text('عرض أفضل المساعدين الموثوقين'),
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // ── رابط سريع للتسجيل كعامل/مساعد ──
          OutlinedButton.icon(
            onPressed: () => Get.toNamed(Routes.helperOnboarding),
            icon: const Icon(Icons.engineering_outlined),
            label: const Text('هل أنت فني؟ سجّل كمساعد في المنصة'),
          ),
        ],
      ),
    );
  }
}
