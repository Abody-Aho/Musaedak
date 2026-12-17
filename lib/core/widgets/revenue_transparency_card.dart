import 'package:flutter/material.dart';

import '../../domain/entities/service_order.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// بطاقة تحليلية بعنوان «توزيع العائد المالي للعملية» لعرضها في اجتماع الشراكة مع "جيب".
///
/// تعرض بالأرقام الحية لكل طلب مكتمل:
/// - إجمالي الفاتورة (أجرة اليد + قطع الغيار المعفاة من العمولة 0%)
/// - صافي مستحقات العامل (رسوم المعاينة + صافي أجرة اليد + قطع الغيار)
/// - عمولة المنصة (10% من أجرة اليد فقط) وتوزيعها الآلي:
///   • حصة محفظة جيب (65% من الصافي)
///   • حصة فريق AlphaOne (35% من الصافي)
///   • مخصص صندوق الطوارئ وتسوية النزاعات (2% من أجرة اليد)
class RevenueTransparencyCard extends StatelessWidget {
  const RevenueTransparencyCard({super.key, required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final invoice = order.invoice;
    if (invoice == null) return const SizedBox.shrink();

    final text = Theme.of(context).textTheme;
    final c = invoice.commission;
    final helperTotal = order.inspectionFee + invoice.helperPayout;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(
          color: AppColors.jaibRed.withValues(alpha: 0.45),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.jaibRedSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.pie_chart_outline_rounded,
                  color: AppColors.jaibRedLight,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('توزيع العائد المالي للعملية', style: text.titleMedium),
                    Text(
                      'شفافية العمولات وصندوق الطوارئ — طلب ${order.id}',
                      style: text.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),

          // ── 1) تفصيل إجمالي الفاتورة ──
          Text('تفصيل الفاتورة والضمان', style: text.titleSmall),
          const SizedBox(height: 6),
          _AmountRow(
            label: 'رسوم المعاينة (0% عمولة — كاملة للعامل)',
            amount: order.inspectionFee,
          ),
          _AmountRow(
            label: 'أجرة اليد / المصنعية (خاضعة لعمولة 10%)',
            amount: invoice.laborAmount,
          ),
          _AmountRow(
            label: 'قطع الغيار (معفاة من العمولة 0%)',
            amount: invoice.sparePartsTotal,
            valueColor: AppColors.success,
          ),
          const SizedBox(height: 6),
          _AmountRow(
            label: 'إجمالي الفاتورة (أجرة اليد + القطع)',
            amount: invoice.customerTotal,
            bold: true,
          ),

          const SizedBox(height: AppSpacing.md),

          // ── 2) صافي مستحقات العامل ──
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.helperModeSoft,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              border: Border.all(
                color: AppColors.helperModeAccent.withValues(alpha: 0.45),
              ),
            ),
            child: _AmountRow(
              label: 'صافي مستحقات العامل (معاينة + مصنعية + قطع)',
              amount: helperTotal,
              valueColor: AppColors.helperModeAccent,
              bold: true,
              bottomPadding: 0,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // ── 3) توزيع عمولة المنصة (10% من أجرة اليد فقط) ──
          Text(
            'توزيع عمولة المنصة (${Formatters.currency(c.totalCommission, short: true)} = 10% من أجرة اليد)',
            style: text.titleSmall?.copyWith(color: AppColors.jaibRedLight),
          ),
          const SizedBox(height: 8),
          _ShareBar(
            label: 'حصة محفظة جيب (65% من صافي العمولة)',
            amount: c.jaibShare,
            ratio: c.totalCommission > 0 ? c.jaibShare / c.totalCommission : 0,
            color: AppColors.jaibRed,
          ),
          const SizedBox(height: 8),
          _ShareBar(
            label: 'حصة فريق AlphaOne (35% من صافي العمولة)',
            amount: c.alphaOneShare,
            ratio:
                c.totalCommission > 0 ? c.alphaOneShare / c.totalCommission : 0,
            color: AppColors.info,
          ),
          const SizedBox(height: 8),
          _ShareBar(
            label: 'مخصص صندوق الطوارئ وتسوية النزاعات (2%)',
            amount: c.emergencyFund,
            ratio:
                c.totalCommission > 0 ? c.emergencyFund / c.totalCommission : 0,
            color: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    this.valueColor,
    this.bold = false,
    this.bottomPadding = 6,
  });

  final String label;
  final int amount;
  final Color? valueColor;
  final bool bold;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: bold ? text.titleSmall : text.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Formatters.currency(amount, short: true),
            style: (bold ? text.titleSmall : text.bodyMedium)?.copyWith(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({
    required this.label,
    required this.amount,
    required this.ratio,
    required this.color,
  });

  final String label;
  final int amount;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              Formatters.currency(amount, short: true),
              style: text.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppColors.surfaceHigh,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
