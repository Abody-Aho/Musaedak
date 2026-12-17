import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/controllers/app_role_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../../../domain/entities/execution_invoice.dart';
import '../../../domain/entities/service_order.dart';
import '../../../routes/app_pages.dart';
import '../controllers/customer_order_controller.dart';

/// شاشة متابعة الطلب الحيّة للعميل:
/// - خطوات دورة الحياة
/// - كشف رقم هاتف المساعد بعد حجز المعاينة
/// - عرض Arrival OTP (4 أرقام)
/// - مراجعة واعتماد/رفض فاتورة التنفيذ المفصلة (أجرة يد خاضعة للعمولة + قطع غيار معفاة)
/// - عرض Completion OTP بعد تمويل الفاتورة في الضمان
class ActiveOrderTrackingView extends GetView<CustomerOrderController> {
  const ActiveOrderTrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    final argOrderId = Get.arguments as String?;
    if (argOrderId != null) {
      controller.openOrder(argOrderId);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('متابعة الطلب والضمان'),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: Center(child: RoleSwitcherPill()),
          ),
        ],
      ),
      body: Obx(() {
        final order = controller.currentOrder;
        if (order == null) {
          return const Center(child: Text('لا يوجد طلب حالياً'));
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          children: [
            _OrderStatusHeader(order: order),
            const SizedBox(height: AppSpacing.md),
            _StatusStepper(status: order.status),
            const SizedBox(height: AppSpacing.md),
            _HelperContactCard(order: order),
            const SizedBox(height: AppSpacing.md),

            // ── رمز الوصول (Arrival OTP) يظهر حتى وصول المساعد ──
            if (order.status == OrderStatus.awaitingAcceptance ||
                order.status == OrderStatus.accepted) ...[
              _OtpDisplayCard(
                title: 'رمز الوصول (Arrival OTP)',
                subtitle:
                    'أعطِ هذا الرمز للمساعد فور وصوله للموقع فقط لتأكيد حضوره واستحقاقه لرسوم المعاينة.',
                code: order.arrivalOtp,
                accent: AppColors.escrowAmber,
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // ── فاتورة التنفيذ المفصلة بانتظار موافقة العميل ──
            if (order.status == OrderStatus.invoiceSubmitted &&
                order.invoice != null) ...[
              _InvoiceReviewCard(
                order: order,
                invoice: order.invoice!,
                isSubmitting: controller.isSubmitting.value,
                onApprove: () => controller.approveInvoice(order.id),
                onReject: () => _showRejectDialog(context, order.id),
                onInspectionOnly: () =>
                    _showInspectionOnlyDialog(context, order.id),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // ── إغلاق بالمعاينة فقط (رفض الفاتورة والاكتفاء بالمعاينة) ──
            if (order.status == OrderStatus.inspectionOnlyClosed) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.hero),
                  border: Border.all(
                    color: AppColors.escrowAmber.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.escrowAmber,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'تم إغلاق الطلب — اكتفاء بالمعاينة',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: AppColors.escrowAmber),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'احتُسبت رسوم المعاينة (${Formatters.currency(order.inspectionFee, short: true)}) لمحفظة المساعد تعويضاً عن حضوره بعد تأكيد Arrival OTP، ولم يُخصم أي مبلغ مقابل الإصلاح.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => Get.offAllNamed(Routes.jaibHome),
                      icon: const Icon(Icons.home_outlined),
                      label: const Text('العودة إلى محفظة جيب'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // ── رمز التسليم النهائي (Completion OTP) بعد تمويل الفاتورة ──
            if (order.status == OrderStatus.inProgress &&
                order.completionOtp != null) ...[
              _OtpDisplayCard(
                title: 'رمز التسليم النهائي (Completion OTP)',
                subtitle:
                    'لا تسلّم هذا الرمز للمساعد إلا بعد انتهاء العمل وتجربته والتأكد من جودته. إدخاله يحرّر الدفع ويفعّل ضمان 7 أيام.',
                code: order.completionOtp!,
                accent: AppColors.success,
              ),
              const SizedBox(height: AppSpacing.md),
              if (order.invoice != null)
                _FundedInvoiceSummary(invoice: order.invoice!),
              const SizedBox(height: AppSpacing.md),
            ],

            // ── عند اكتمال الطلب: زر الانتقال لشاشة الضمان والتقييم ──
            if (order.status == OrderStatus.completed) ...[
              ElevatedButton.icon(
                onPressed: () => Get.offNamed(
                  Routes.completionWarranty,
                  arguments: order.id,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.black,
                ),
                icon: const Icon(Icons.verified_user_rounded),
                label: const Text('عرض الإيصال والتقييم وضمان 7 أيام'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // ── زر اختصار للعرض الحي: التبديل لوضع المساعد لتنفيذ الخطوة التالية ──
            if (order.status == OrderStatus.awaitingAcceptance ||
                order.status == OrderStatus.accepted ||
                order.status == OrderStatus.arrived ||
                order.status == OrderStatus.inProgress) ...[
              OutlinedButton.icon(
                onPressed: () => Get.find<AppRoleController>()
                    .switchToHelper(helperId: order.helperId),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.helperModeAccent),
                  foregroundColor: AppColors.helperModeAccent,
                ),
                icon: const Icon(Icons.engineering_rounded),
                label: Text(_helperNextActionHint(order.status)),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],

            // ── إلغاء الطلب قبل الوصول مع استرجاع كامل ──
            if (order.status == OrderStatus.awaitingAcceptance ||
                order.status == OrderStatus.accepted)
              TextButton.icon(
                onPressed: controller.isSubmitting.value
                    ? null
                    : () => controller.cancelOrder(order.id),
                icon: const Icon(Icons.cancel_outlined, color: AppColors.error),
                label: const Text(
                  'إلغاء الطلب واسترجاع رسوم المعاينة',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
          ],
        );
      }),
    );
  }

  String _helperNextActionHint(OrderStatus status) => switch (status) {
        OrderStatus.awaitingAcceptance =>
          'للعرض الحي: انتقل لوضع المساعد لقبول الطلب',
        OrderStatus.accepted =>
          'للعرض الحي: انتقل لوضع المساعد لإدخال Arrival OTP',
        OrderStatus.arrived =>
          'للعرض الحي: انتقل لوضع المساعد لإرسال الفاتورة المفصلة',
        OrderStatus.inProgress =>
          'للعرض الحي: انتقل لوضع المساعد لإدخال Completion OTP',
        _ => 'الانتقال لوضع المساعد',
      };

  void _showInspectionOnlyDialog(BuildContext context, String orderId) {
    Get.dialog<void>(
      AlertDialog(
        title: const Text('رفض الفاتورة والاكتفاء بالمعاينة'),
        content: const Text(
          'سيتم إغلاق الطلب بأمان دون خصم قيمة الإصلاح أو قطع الغيار، بينما تبقى رسوم المعاينة (2,500 ر.ي) في محفظة المساعد تعويضاً عن حضوره للموقع.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<void>(),
            child: const Text('تراجع'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back<void>();
              controller.closeAsInspectionOnly(orderId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.escrowAmber,
              foregroundColor: Colors.black,
              minimumSize: const Size(120, 42),
            ),
            child: const Text('تأكيد الاكتفاء بالمعاينة'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String orderId) {
    final reasonCtrl = TextEditingController();
    Get.dialog<void>(
      AlertDialog(
        title: const Text('رفض الفاتورة وطلب تعديل'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'سبب الرفض',
            hintText: 'مثال: سعر القطعة أعلى من المتفق عليه',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<void>(),
            child: const Text('تراجع'),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonCtrl.text.trim();
              if (reason.isEmpty) return;
              Get.back<void>();
              controller.rejectInvoice(orderId, reason);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 42)),
            child: const Text('إرسال الرفض'),
          ),
        ],
      ),
    );
  }
}

class _OrderStatusHeader extends StatelessWidget {
  const _OrderStatusHeader({required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'طلب رقم ${order.id}',
                  style: text.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: 2),
                Text(order.trade.labelAr, style: text.titleLarge),
                const SizedBox(height: 4),
                Text(
                  '${order.district} • ${order.issueDescription}',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _statusColor(order.status).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              order.status.labelAr,
              style: text.bodySmall?.copyWith(
                color: _statusColor(order.status),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(OrderStatus s) => switch (s) {
        OrderStatus.completed => AppColors.success,
        OrderStatus.cancelled || OrderStatus.expired => AppColors.error,
        OrderStatus.inspectionOnlyClosed => AppColors.info,
        OrderStatus.invoiceSubmitted => AppColors.jaibRedLight,
        _ => AppColors.escrowAmber,
      };
}

class _StatusStepper extends StatelessWidget {
  const _StatusStepper({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    const steps = [
      (OrderStatus.awaitingAcceptance, 'حجز المعاينة'),
      (OrderStatus.accepted, 'قبول المساعد'),
      (OrderStatus.arrived, 'إثبات الوصول'),
      (OrderStatus.invoiceSubmitted, 'الفاتورة'),
      (OrderStatus.inProgress, 'التنفيذ'),
      (OrderStatus.completed, 'التسليم'),
    ];

    final currentIdx = steps.indexWhere((s) => s.$1 == status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: List.generate(steps.length, (i) {
          final done = currentIdx >= i && currentIdx != -1;
          final active = currentIdx == i;
          return Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: done
                      ? (active ? AppColors.jaibRed : AppColors.success)
                      : AppColors.surfaceHigh,
                  child: Icon(
                    done ? Icons.check_rounded : Icons.circle,
                    size: done ? 14 : 6,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i].$2,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 9.5,
                        color: done
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                        fontWeight:
                            active ? FontWeight.w700 : FontWeight.w500,
                      ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _HelperContactCard extends StatelessWidget {
  const _HelperContactCard({required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.surfaceElevated,
            child: Icon(Icons.engineering_rounded, color: AppColors.jaibRedLight),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.helperName, style: text.titleSmall),
                Row(
                  children: [
                    Icon(
                      order.isPhoneRevealed
                          ? Icons.lock_open_rounded
                          : Icons.lock_rounded,
                      size: 13,
                      color: order.isPhoneRevealed
                          ? AppColors.success
                          : AppColors.escrowAmber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order.visibleHelperPhone,
                      textDirection: TextDirection.ltr,
                      style: text.bodySmall?.copyWith(
                        color: order.isPhoneRevealed
                            ? AppColors.success
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (order.isPhoneRevealed)
            IconButton(
              tooltip: 'نسخ الرقم',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: order.visibleHelperPhone));
                Get.snackbar(
                  'تم النسخ',
                  'رقم المساعد: ${order.visibleHelperPhone}',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 19),
            ),
        ],
      ),
    );
  }
}

class _OtpDisplayCard extends StatelessWidget {
  const _OtpDisplayCard({
    required this.title,
    required this.subtitle,
    required this.code,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final String code;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.pin_outlined, color: accent, size: 20),
              const SizedBox(width: 6),
              Text(title, style: text.titleMedium?.copyWith(color: accent)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: code.split('').map((digit) {
                return Container(
                  width: 48,
                  height: 54,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    border: Border.all(color: accent, width: 1.4),
                  ),
                  child: Center(
                    child: Text(
                      digit,
                      style: text.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 24,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _InvoiceReviewCard extends StatelessWidget {
  const _InvoiceReviewCard({
    required this.order,
    required this.invoice,
    required this.isSubmitting,
    required this.onApprove,
    required this.onReject,
    required this.onInspectionOnly,
  });

  final ServiceOrder order;
  final ExecutionInvoice invoice;
  final bool isSubmitting;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onInspectionOnly;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = invoice.commission;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: AppColors.jaibRed.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: AppColors.jaibRedLight),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'المرحلة 2 — فاتورة التنفيذ المفصّلة',
                  style: text.titleMedium?.copyWith(color: AppColors.jaibRedLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // 1) أجرة اليد
          Text('1. أجرة اليد (المصنعية) — خاضعة لعمولة 10%', style: text.titleSmall),
          const SizedBox(height: 4),
          _LineItem(
            invoice.laborDescription,
            Formatters.currency(invoice.laborAmount, short: true),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: Text(
              'تشمل عمولة المنصة (${Formatters.currency(c.totalCommission, short: true)}): '
              'جيب ${Formatters.currency(c.jaibShare, short: true)} • '
              'AlphaOne ${Formatters.currency(c.alphaOneShare, short: true)} • '
              'صندوق الطوارئ ${Formatters.currency(c.emergencyFund, short: true)}',
              style: text.bodySmall?.copyWith(fontSize: 11),
            ),
          ),

          // 2) قطع الغيار
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('2. قطع الغيار', style: text.titleSmall),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  'معفاة من العمولة 0%',
                  style: text.bodySmall?.copyWith(
                    color: AppColors.success,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (invoice.spareParts.isEmpty)
            Text('لا توجد قطع غيار', style: text.bodySmall)
          else
            ...invoice.spareParts.map(
              (p) => _LineItem(
                '${p.name} (×${p.quantity})',
                Formatters.currency(p.total, short: true),
              ),
            ),

          const Divider(height: 22),
          _LineItem(
            'الإجمالي المطلوب حجزه في الضمان',
            Formatters.currency(invoice.customerTotal),
            bold: true,
            valueColor: AppColors.escrowAmber,
          ),
          const SizedBox(height: AppSpacing.lg),

          Row(
            children: [
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: isSubmitting ? null : onApprove,
                  icon: const Icon(Icons.lock_rounded, size: 18),
                  label: const Text('اعتماد وحجز في الضمان'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: isSubmitting ? null : onReject,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                    foregroundColor: AppColors.error,
                  ),
                  child: const Text('تعديل'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: isSubmitting ? null : onInspectionOnly,
              icon: const Icon(
                Icons.do_not_disturb_on_outlined,
                size: 18,
                color: AppColors.escrowAmber,
              ),
              label: const Text(
                'رفض الفاتورة والاكتفاء بالمعاينة (2,500 ر.ي فقط)',
                style: TextStyle(color: AppColors.escrowAmber),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FundedInvoiceSummary extends StatelessWidget {
  const _FundedInvoiceSummary({required this.invoice});

  final ExecutionInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الفاتورة محجوزة في الضمان (جاري التنفيذ)', style: text.titleSmall),
          const SizedBox(height: 8),
          _LineItem(
            'أجرة اليد (${invoice.laborDescription})',
            Formatters.currency(invoice.laborAmount, short: true),
          ),
          _LineItem(
            'قطع الغيار (0% عمولة)',
            Formatters.currency(invoice.sparePartsTotal, short: true),
          ),
          const Divider(height: 16),
          _LineItem(
            'المبلغ المحجوز في الضمان',
            Formatters.currency(invoice.customerTotal),
            bold: true,
            valueColor: AppColors.escrowAmber,
          ),
        ],
      ),
    );
  }
}

class _LineItem extends StatelessWidget {
  const _LineItem(
    this.label,
    this.value, {
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: bold ? text.titleSmall : text.bodyMedium,
            ),
          ),
          Text(
            value,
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
