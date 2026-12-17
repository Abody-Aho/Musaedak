import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/wallet_account.dart';
import '../../domain/repositories/payment_gateway_repo.dart';
import '../../routes/app_pages.dart';
import '../config/app_config.dart';
import '../constants/app_constants.dart';
import '../controllers/app_role_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// زر تبديل فوري مدمج في شريط التطبيق للتنقل بين (وضع العميل) و(وضع المساعد).
class RoleSwitcherPill extends StatelessWidget {
  const RoleSwitcherPill({super.key});

  @override
  Widget build(BuildContext context) {
    final roleCtrl = Get.find<AppRoleController>();
    return Obx(() {
      final isHelper = roleCtrl.isHelperMode;
      final accent = isHelper ? AppColors.helperModeAccent : AppColors.jaibRed;
      final pending = roleCtrl.pendingHelperActionsCount;

      return InkWell(
        onTap: roleCtrl.toggleRole,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: accent.withValues(alpha: 0.65), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isHelper
                    ? Icons.engineering_rounded
                    : Icons.swap_horiz_rounded,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 5),
              Text(
                isHelper ? 'وضع العميل' : 'وضع المساعد',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
              ),
              if (!isHelper && pending > 0) ...[
                const SizedBox(width: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: const BoxDecoration(
                    color: AppColors.jaibRed,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$pending',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

/// قائمة جانبية موحدة للتبديل بين الأدوار، اختيار المساعد النشط،
/// ومراقبة دفتر المنصة (جيب 65% / AlphaOne 35% / صندوق الطوارئ 2%).
class RoleSwitcherDrawer extends StatelessWidget {
  const RoleSwitcherDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final roleCtrl = Get.find<AppRoleController>();
    final paymentRepo = Get.find<PaymentGatewayRepository>();
    final text = Theme.of(context).textTheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.walletCardGradient,
                    borderRadius: BorderRadius.circular(AppRadius.tile),
                  ),
                  child: const Icon(
                    Icons.handyman_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppConstants.appName} × ${AppConstants.hostWalletName}',
                        style: text.titleMedium,
                      ),
                      Text(
                        AppConstants.demoBadgeText,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.jaibRedLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Text(
              'التبديل الفوري للأدوار (للعرض الحي)',
              style: text.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(
              () => Column(
                children: [
                  _RoleTile(
                    title: 'وضع العميل (محفظة جيب)',
                    subtitle: 'طلب فني، دفع الضمان، متابعة OTP والضمان',
                    icon: Icons.person_rounded,
                    accent: AppColors.jaibRed,
                    selected: roleCtrl.isCustomerMode,
                    onTap: () {
                      Navigator.of(context).pop();
                      roleCtrl.switchToCustomer();
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _RoleTile(
                    title: 'وضع المساعد (الفني)',
                    subtitle: 'استقبال الطلبات، إثبات الوصول، إرسال الفاتورة',
                    icon: Icons.engineering_rounded,
                    accent: AppColors.helperModeAccent,
                    selected: roleCtrl.isHelperMode,
                    onTap: () {
                      Navigator.of(context).pop();
                      roleCtrl.switchToHelper();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              tileColor: AppColors.surface,
              leading: const Icon(
                Icons.badge_outlined,
                color: AppColors.escrowAmber,
              ),
              title: const Text('سجّل كمساعد (عامل جديد)'),
              subtitle: const Text('انضمام بالبطاقة والتزكية + فترة تجربة'),
              trailing: const Icon(Icons.chevron_left_rounded, size: 20),
              onTap: () {
                Navigator.of(context).pop();
                Get.toNamed(Routes.helperOnboarding);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            Text(
              'دفتر المنصة الحي (تقسيم العمولات)',
              style: text.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.sm),
            StreamBuilder<void>(
              stream: paymentRepo.onLedgerChanged,
              builder: (context, _) => FutureBuilder<PlatformLedger>(
                future: paymentRepo.getPlatformLedger(),
                builder: (context, snap) {
                  final l = snap.data;
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.tile),
                    ),
                    child: Column(
                      children: [
                        _LedgerRow(
                          label: 'الضمان المعلّق حالياً',
                          value: Formatters.currency(
                            l?.totalEscrowHeld ?? 0,
                            short: true,
                          ),
                          color: AppColors.escrowAmber,
                        ),
                        const SizedBox(height: 6),
                        _LedgerRow(
                          label: 'حصة جيب (65% من الصافي)',
                          value: Formatters.currency(
                            l?.jaibRevenue ?? 0,
                            short: true,
                          ),
                          color: AppColors.jaibRedLight,
                        ),
                        const SizedBox(height: 6),
                        _LedgerRow(
                          label: 'حصة AlphaOne (35%)',
                          value: Formatters.currency(
                            l?.alphaOneRevenue ?? 0,
                            short: true,
                          ),
                          color: AppColors.info,
                        ),
                        const SizedBox(height: 6),
                        _LedgerRow(
                          label: 'صندوق الطوارئ (2%)',
                          value: Formatters.currency(
                            l?.emergencyFund ?? 0,
                            short: true,
                          ),
                          color: AppColors.success,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            if (AppConfig.isDemoMode)
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  Get.dialog<void>(
                    AlertDialog(
                      title: const Text('إعادة ضبط بيانات العرض'),
                      content: const Text(
                        'سيتم تصفير جميع الطلبات والعمولات وإعادة رصيد العميل إلى 150,000 ريال يمني استعداداً لعرض تجريبي جديد.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Get.back<void>(),
                          child: const Text('إلغاء'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Get.back<void>();
                            roleCtrl.resetDemoData();
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(120, 42),
                          ),
                          child: const Text('إعادة الضبط'),
                        ),
                      ],
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.escrowAmber),
                  foregroundColor: AppColors.escrowAmber,
                ),
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('إعادة ضبط بيانات العرض (Reset Demo)'),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.14) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          border: Border.all(
            color: selected ? accent : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 24),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text(
                    subtitle,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle_rounded, color: accent, size: 20),
          ],
        ),
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
