import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/controllers/app_role_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/revenue_transparency_card.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../../../domain/entities/service_order.dart';
import '../controllers/helper_dashboard_controller.dart';

/// مساحة تنفيذ الطلب للمساعد:
/// 1) إدخال Arrival OTP لإثبات الوصول وتحرير رسوم المعاينة (2,500 ر.ي)
/// 2) بناء وإرسال الفاتورة المفصلة (أجرة يد خاضعة للعمولة + قطع غيار معفاة 0%)
/// 3) إدخال Completion OTP لتحرير المستحقات وتفعيل ضمان 7 أيام
class HelperInvoiceBuilderView extends GetView<HelperDashboardController> {
  const HelperInvoiceBuilderView({super.key});

  @override
  Widget build(BuildContext context) {
    final argId = Get.arguments as String?;
    if (argId != null) {
      controller.selectedOrderId.value = argId;
    }
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة تنفيذ الطلب والفاتورة'),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12),
            child: Center(child: RoleSwitcherPill()),
          ),
        ],
      ),
      body: Obx(() {
        final order = controller.selectedOrder;
        if (order == null) {
          return const Center(child: Text('الطلب غير موجود'));
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xxl,
          ),
          children: [
            // ── بطاقة معلومات الطلب ──
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('طلب ${order.id}', style: text.titleMedium),
                      Text(
                        order.status.labelAr,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.helperModeAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('العميل: ${order.customerName} (${order.customerPhone})',
                      style: text.bodySmall),
                  Text('الموقع: ${order.district} • ${order.issueDescription}',
                      style: text.bodySmall),
                  if (order.invoiceRejectionReason != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.jaibRedSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'سبب رفض الفاتورة السابقة: ${order.invoiceRejectionReason}',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.jaibRedLight,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── الخطوة 1: إدخال Arrival OTP ──
            if (order.status == OrderStatus.accepted) ...[
              _OtpEntryCard(
                title: 'إثبات الوصول (Arrival OTP)',
                subtitle:
                    'أدخل الرمز المكون من 4 أرقام الموجود لدى العميل لتأكيد حضورك واستلام رسوم المعاينة (2,500 ر.ي) فوراً في محفظتك.',
                otpController: controller.arrivalOtpController,
                buttonLabel: 'تأكيد الوصول واستلام رسوم المعاينة',
                isSubmitting: controller.isSubmitting.value,
                accent: AppColors.escrowAmber,
                demoHint: 'تلميح العرض الحي — رمز العميل: ${order.arrivalOtp}',
                onSubmit: () => controller.verifyArrival(order.id),
              ),
            ],

            // ── الخطوة 2: بناء الفاتورة المفصلة ──
            if (order.status == OrderStatus.arrived) ...[
              _ItemizedInvoiceForm(
                controller: controller,
                orderId: order.id,
              ),
            ],

            // ── بانتظار موافقة العميل ──
            if (order.status == OrderStatus.invoiceSubmitted) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.hero),
                  border: Border.all(
                    color: AppColors.escrowAmber.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.hourglass_top_rounded,
                      color: AppColors.escrowAmber,
                      size: 40,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('تم إرسال الفاتورة للعميل', style: text.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'بانتظار مراجعة العميل واعتماد الفاتورة وحجز قيمتها في الضمان.',
                      textAlign: TextAlign.center,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton.icon(
                      onPressed: () => Get.find<AppRoleController>()
                          .switchToCustomer(openActiveOrder: true),
                      icon: const Icon(Icons.person_rounded),
                      label: const Text(
                        'للعرض الحي: انتقل لوضع العميل لاعتماد الفاتورة',
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ── الخطوة 3: إدخال Completion OTP ──
            if (order.status == OrderStatus.inProgress) ...[
              _OtpEntryCard(
                title: 'التسليم النهائي (Completion OTP)',
                subtitle:
                    'بعد إتمام العمل وموافقة العميل، أدخل رمز التسليم النهائي لتحويل صافي أجرة اليد + قيمة قطع الغيار لمحفظتك وتفعيل ضمان 7 أيام.',
                otpController: controller.completionOtpController,
                buttonLabel: 'تأكيد التسليم وتحرير المستحقات',
                isSubmitting: controller.isSubmitting.value,
                accent: AppColors.success,
                demoHint: order.completionOtp != null
                    ? 'تلميح العرض الحي — رمز العميل: ${order.completionOtp}'
                    : null,
                onSubmit: () => controller.completeOrderWithOtp(order.id),
              ),
            ],

            // ── مكتمل ──
            if (order.status == OrderStatus.completed) ...[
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
                      size: 46,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      order.isWarrantyVisit
                          ? 'تم إتمام زيارة الضمان المجانية!'
                          : 'تم تسليم الطلب وتحويل مستحقاتك!',
                      style: text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    if (order.invoice != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'إجمالي ما دخل محفظتك: ${Formatters.currency(order.inspectionFee + order.invoice!.helperPayout)}',
                        style: text.titleSmall?.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (order.invoice != null) ...[
                const SizedBox(height: AppSpacing.md),
                RevenueTransparencyCard(order: order),
              ],
              const SizedBox(height: AppSpacing.md),

              // ── تقييم العامل للعميل (التقييم المتبادل 5 نجوم) ──
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: order.helperRatingForCustomer != null
                    ? Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: AppColors.escrowAmber),
                          const SizedBox(width: 8),
                          Text(
                            'تقييمك للعميل: ${order.helperRatingForCustomer} / 5 نجوم',
                            style: text.titleSmall,
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('قيّم تعامل العميل (${order.customerName})',
                              style: text.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (i) {
                              final star = i + 1;
                              final selected = star <=
                                  controller.selectedCustomerStars.value;
                              return IconButton(
                                onPressed: () => controller
                                    .selectedCustomerStars.value = star,
                                icon: Icon(
                                  selected
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: AppColors.escrowAmber,
                                  size: 32,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: controller.customerReviewController,
                            decoration: const InputDecoration(
                              labelText: 'ملاحظات عن العميل (اختياري)',
                              hintText: 'مثال: متعاون والوصف مطابق للعطل',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ElevatedButton(
                            onPressed: controller.isSubmitting.value
                                ? null
                                : () =>
                                    controller.submitCustomerRating(order.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.helperModeAccent,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('إرسال تقييم العميل'),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton.icon(
                onPressed: () => Get.find<AppRoleController>()
                    .switchToCustomer(openActiveOrder: false),
                icon: const Icon(Icons.person_rounded),
                label: const Text('العودة لوضع العميل (رؤية الإيصال والضمان)'),
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _OtpEntryCard extends StatelessWidget {
  const _OtpEntryCard({
    required this.title,
    required this.subtitle,
    required this.otpController,
    required this.buttonLabel,
    required this.isSubmitting,
    required this.accent,
    required this.onSubmit,
    this.demoHint,
  });

  final String title;
  final String subtitle;
  final TextEditingController otpController;
  final String buttonLabel;
  final bool isSubmitting;
  final Color accent;
  final VoidCallback onSubmit;
  final String? demoHint;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: accent.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.titleLarge?.copyWith(color: accent)),
          const SizedBox(height: 6),
          Text(subtitle, style: text.bodySmall),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: text.headlineSmall?.copyWith(letterSpacing: 12),
            decoration: const InputDecoration(
              labelText: 'أدخل الرمز (4 أرقام)',
              counterText: '',
            ),
          ),
          if (demoHint != null) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: () {
                final code = demoHint!.split(':').last.trim();
                otpController.text = code;
              },
              child: Text(
                '$demoHint (اضغط للتعبئة السريعة)',
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(
                  color: AppColors.helperModeAccent,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: isSubmitting ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
            ),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _ItemizedInvoiceForm extends StatelessWidget {
  const _ItemizedInvoiceForm({
    required this.controller,
    required this.orderId,
  });

  final HelperDashboardController controller;
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── القسم 1: أجرة اليد (المصنعية) ──
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('1. أجرة اليد (المصنعية) — إجباري', style: text.titleMedium),
              Text(
                'تخضع لعمولة المنصة 10% (2% صندوق طوارئ + 65% جيب / 35% AlphaOne)',
                style: text.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller.laborDescController,
                decoration: const InputDecoration(
                  labelText: 'وصف أعمال المصنعية',
                  hintText: 'مثال: فحص الدائرة وتبديل منظم الشحن',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller.laborAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'قيمة أجرة اليد (بالريال اليمني)',
                  hintText: 'مثال: 20000',
                  suffixText: 'ر.ي',
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // ── القسم 2: قطع الغيار (معفاة من العمولة 0%) ──
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('2. قطع الغيار (0% عمولة)', style: text.titleMedium),
                  TextButton.icon(
                    onPressed: () => _showAddPartDialog(context),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                    label: const Text('إضافة قطعة'),
                  ),
                ],
              ),
              Obx(() {
                final parts = controller.spareParts;
                if (parts.isEmpty) {
                  return Text(
                    'لا توجد قطع غيار مضافة (اختياري). كل قطعة تُضاف تُعفى تماماً من العمولة.',
                    style: text.bodySmall,
                  );
                }
                return Column(
                  children: List.generate(parts.length, (i) {
                    final p = parts[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${p.name} (×${p.quantity})'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Formatters.currency(p.total, short: true),
                            style: text.titleSmall
                                ?.copyWith(color: AppColors.success),
                          ),
                          IconButton(
                            onPressed: () => controller.removeSparePartAt(i),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.error,
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // ── المعاينة الحية لحساب العمولة وصافي أرباح الفني ──
        Obx(() {
          final c = controller.liveCommission;
          final partsTotal = controller.sparePartsTotal;
          final customerTotal = c.laborAmount + partsTotal;
          final helperNet = c.helperNetLabor + partsTotal;

          return Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: AppColors.helperModeAccent.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('المعاينة الحية للتوزيع المالي', style: text.titleSmall),
                const SizedBox(height: 8),
                _CalcRow('إجمالي الفاتورة على العميل', customerTotal),
                _CalcRow('عمولة المنصة (10% على أجرة اليد فقط)', -c.totalCommission,
                    color: AppColors.jaibRedLight),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'تفصيل العمولة: جيب ${Formatters.amount(c.jaibShare)} • '
                    'AlphaOne ${Formatters.amount(c.alphaOneShare)} • '
                    'صندوق الطوارئ ${Formatters.amount(c.emergencyFund)} ر.ي',
                    style: text.bodySmall?.copyWith(fontSize: 11),
                  ),
                ),
                _CalcRow('قطع الغيار (معفاة 0%)', partsTotal,
                    color: AppColors.success),
                const Divider(height: 16),
                _CalcRow(
                  'صافي ما سيصل لمحفظتك',
                  helperNet,
                  color: AppColors.helperModeAccent,
                  bold: true,
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: AppSpacing.lg),

        Obx(
          () => ElevatedButton.icon(
            onPressed: controller.isSubmitting.value
                ? null
                : () => controller.submitInvoice(orderId),
            icon: const Icon(Icons.send_rounded),
            label: const Text('إرسال الفاتورة المفصلة للعميل'),
          ),
        ),
      ],
    );
  }

  void _showAddPartDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');

    Get.dialog<void>(
      AlertDialog(
        title: const Text('إضافة قطعة غيار (0% عمولة)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم القطعة',
                hintText: 'مثال: منظم شحن 60 أمبير',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'السعر (ر.ي)',
                hintText: '35000',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'الكمية'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<void>(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
              Get.back<void>();
              controller.addSparePart(nameCtrl.text, price, qty);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(96, 42)),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class _CalcRow extends StatelessWidget {
  const _CalcRow(
    this.label,
    this.amount, {
    this.color,
    this.bold = false,
  });

  final String label;
  final int amount;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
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
              color: color ?? AppColors.textPrimary,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
