import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/trade_categories.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../controllers/helper_dashboard_controller.dart';

/// شاشة تسجيل وانضمام عامل/مساعد جديد (Helper Onboarding):
/// - الاسم الكامل، التخصص، المديرية في صنعاء، رقم الجوال
/// - رقم وصورة البطاقة الشخصية للتحقق الأمني
/// - رفع صور الأعمال السابقة
/// - التزكية المهنية (مصدر التزكية + اسم المحل/المعهد)
/// - توضيح شروط القبول ونظام "فترة التجربة (أول 3 طلبات تحت المراقبة)"
class HelperOnboardingView extends GetView<HelperDashboardController> {
  const HelperOnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجّل كمساعد في مساعدك'),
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
          // ── إشعار نظام فترة التجربة ──
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.infoSoft,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: AppColors.info.withValues(alpha: 0.65),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_user_outlined,
                        color: AppColors.info),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'شروط القبول ونظام فترة التجربة',
                        style:
                            text.titleSmall?.copyWith(color: AppColors.info),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '• بعد التحقق من البطاقة الشخصية والتزكية المهنية، يدخل المساعد الجديد "فترة التجربة" لأول ${AppConstants.probationOrdersCount} طلبات تحت المراقبة وتقييم العملاء.\n'
                  '• عند إغلاقها بنجاح داخل التطبيق يحصل تلقائياً على شارة "${AppConstants.trustedBadgeText}" وأولوية في الظهور.',
                  style: text.bodySmall?.copyWith(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ── البيانات الأساسية ──
          Text('1. البيانات الشخصية والتخصص', style: text.titleMedium),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller.fullNameController,
            decoration: const InputDecoration(
              labelText: 'الاسم الكامل (ثلاثي على الأقل)',
              hintText: 'مثال: سالم محمد عبدالله اليافعي',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller.phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'رقم الجوال المرتبط بمحفظة جيب',
              hintText: '77XXXXXXX',
              prefixIcon: Icon(Icons.phone_android_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Obx(
            () => DropdownButtonFormField<TradeCategory>(
              initialValue: controller.regTrade.value,
              dropdownColor: AppColors.surfaceElevated,
              decoration: const InputDecoration(
                labelText: 'التخصص الدقيق',
                prefixIcon: Icon(Icons.handyman_outlined),
              ),
              items: TradeCategory.values
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(t.labelAr),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) controller.regTrade.value = v;
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Obx(
            () => DropdownButtonFormField<String>(
              initialValue: controller.regDistrict.value,
              dropdownColor: AppColors.surfaceElevated,
              decoration: const InputDecoration(
                labelText: 'المديرية / الحي في صنعاء',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: AppConstants.sanaaDistricts
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                if (v != null) controller.regDistrict.value = v;
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller.yearsExpController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'سنوات الخبرة',
              prefixIcon: Icon(Icons.work_history_outlined),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── التحقق الأمني بالبطاقة الشخصية ──
          Text('2. التحقق الأمني (البطاقة الشخصية)', style: text.titleMedium),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller.nationalIdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'رقم البطاقة الشخصية',
              hintText: '8 إلى 12 رقماً',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Obx(() {
            final attached = controller.hasNationalIdPhoto.value;
            return InkWell(
              onTap: controller.toggleNationalIdPhoto,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: attached ? AppColors.successSoft : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                  border: Border.all(
                    color: attached ? AppColors.success : AppColors.outlineMuted,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      attached
                          ? Icons.check_circle_rounded
                          : Icons.add_a_photo_outlined,
                      color: attached ? AppColors.success : AppColors.jaibRedLight,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        attached
                            ? 'تم إرفاق صورة البطاقة الشخصية (national_id_front.jpg)'
                            : 'اضغط لرفع صورة البطاقة الشخصية (مطلوب للتحقق الأمني)',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: AppSpacing.xl),

          // ── التزكية المهنية ──
          Text('3. التزكية المهنية', style: text.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Obx(
            () => DropdownButtonFormField<String>(
              initialValue: controller.regEndorsementSource.value,
              dropdownColor: AppColors.surfaceElevated,
              decoration: const InputDecoration(
                labelText: 'جهة التزكية المهنية',
                prefixIcon: Icon(Icons.verified_outlined),
              ),
              items: AppConstants.endorsementSources
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) {
                if (v != null) controller.regEndorsementSource.value = v;
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller.endorsementDetailsController,
            decoration: const InputDecoration(
              labelText: 'اسم المحل المعروف / المعهد المهني المُزكّي',
              hintText: 'مثال: مركز الطاقة الحديث - شارع تعز',
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── صور الأعمال السابقة ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('4. صور أعمال سابقة', style: text.titleMedium),
              TextButton.icon(
                onPressed: controller.addMockPortfolioPhoto,
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: const Text('إضافة صورة'),
              ),
            ],
          ),
          Obx(() {
            final photos = controller.portfolioPhotos;
            if (photos.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                ),
                child: Text(
                  'أضف صورة واحدة على الأقل من أعمالك السابقة لتوثيق مهارتك.',
                  style: text.bodySmall,
                ),
              );
            }
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(photos.length, (i) {
                return Chip(
                  avatar: const Icon(Icons.image_outlined, size: 16),
                  label: Text(photos[i], style: text.bodySmall),
                  onDeleted: () => controller.removePortfolioPhoto(i),
                );
              }),
            );
          }),

          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller.bioController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'نبذة مختصرة عن خبراتك (اختياري)',
              hintText: 'مثال: صيانة انفرترات هجينة وبطاريات ليثيوم',
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          Obx(
            () => ElevatedButton.icon(
              onPressed: controller.isSubmitting.value
                  ? null
                  : controller.submitHelperRegistration,
              icon: controller.isSubmitting.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.how_to_reg_rounded),
              label: const Text('إرسال الطلب وبدء فترة التجربة'),
            ),
          ),
        ],
      ),
    );
  }
}
