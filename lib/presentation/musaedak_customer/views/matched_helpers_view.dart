import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../../../domain/entities/helper_profile.dart';
import '../controllers/customer_order_controller.dart';

/// شاشة أفضل 3-5 مساعدين مرتّبين بخوارزمية الترتيب (Ranking Boost)
/// مع إخفاء رقم الهاتف (77*******) لمنع التسرب خارج التطبيق.
class MatchedHelpersView extends GetView<CustomerOrderController> {
  const MatchedHelpersView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text('أفضل مساعدي ${controller.selectedTrade.value.shortLabelAr}'),
        ),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: Center(child: RoleSwitcherPill()),
          ),
        ],
      ),
      body: Obx(() {
        final list = controller.matchedHelpers;
        if (list.isEmpty) {
          return const Center(child: Text('لا يوجد مساعدون متاحون حالياً'));
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          children: [
            // ── شريط شرح الخوارزمية وحماية الخصوصية ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(
                  color: AppColors.escrowAmber.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.escrowAmber,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'الترتيب يرفع الفنيين ذوي نسبة الإغلاق العالية داخل التطبيق. رقم الهاتف يبقى مخفياً (77*******) ولا يظهر إلا بعد حجز رسوم المعاينة في الضمان.',
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...list.map(
              (ranked) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _HelperCard(
                  ranked: ranked,
                  customerDistrict: controller.selectedDistrict.value,
                  onSelect: () => controller.chooseHelperForInspection(ranked),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _HelperCard extends StatelessWidget {
  const _HelperCard({
    required this.ranked,
    required this.customerDistrict,
    required this.onSelect,
  });

  final RankedHelper ranked;
  final String customerDistrict;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final h = ranked.helper;
    final b = ranked.breakdown;
    final text = Theme.of(context).textTheme;
    final sameDistrict = h.district == customerDistrict;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: ranked.rank == 1
              ? AppColors.jaibRed.withValues(alpha: 0.65)
              : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: ranked.rank == 1
                    ? AppColors.jaibRedSoft
                    : AppColors.surfaceElevated,
                child: Text(
                  '#${ranked.rank}',
                  style: text.titleMedium?.copyWith(
                    color: ranked.rank == 1
                        ? AppColors.jaibRedLight
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(h.fullName, style: text.titleMedium),
                        ),
                        _StatusBadge(helper: h),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_outlined,
                          size: 14,
                          color: AppColors.trustedGold,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            h.endorsement.source,
                            style: text.bodySmall?.copyWith(
                              color: AppColors.trustedGold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // ── مؤشرات الترتيب والأداء ──
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _MetricChip(
                icon: Icons.star_rounded,
                iconColor: AppColors.escrowAmber,
                label: h.ratingsCount > 0
                    ? '${h.rating.toStringAsFixed(1)} (${h.ratingsCount})'
                    : 'جديد',
              ),
              _MetricChip(
                icon: Icons.location_on_outlined,
                iconColor:
                    sameDistrict ? AppColors.success : AppColors.textSecondary,
                label: sameDistrict ? '${h.district} (قريب)' : h.district,
              ),
              _MetricChip(
                icon: Icons.trending_up_rounded,
                iconColor:
                    b.isBoosted ? AppColors.success : AppColors.textSecondary,
                label: 'إغلاق داخل التطبيق ${Formatters.percent(b.closureRate)}',
              ),
              _MetricChip(
                icon: Icons.bolt_rounded,
                iconColor: AppColors.info,
                label: 'الدرجة ${b.total.toStringAsFixed(0)}/100',
              ),
            ],
          ),

          if (h.bio != null && h.bio!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              h.bio!,
              style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],

          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),

          // ── رقم الهاتف المخفي + زر الاختيار ──
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      size: 14,
                      color: AppColors.escrowAmber,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      h.maskedPhone,
                      textDirection: TextDirection.ltr,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: onSelect,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(140, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: const Text('اختيار المساعد'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.helper});

  final HelperProfile helper;

  @override
  Widget build(BuildContext context) {
    final trusted = helper.isTrusted;
    final color = trusted ? AppColors.success : AppColors.info;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            trusted ? Icons.verified_rounded : Icons.hourglass_bottom_rounded,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            trusted
                ? AppConstants.trustedBadgeText
                : 'تجربة (${helper.completedProbationOrders}/${AppConstants.probationOrdersCount})',
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                ),
          ),
        ],
      ),
    );
  }
}
