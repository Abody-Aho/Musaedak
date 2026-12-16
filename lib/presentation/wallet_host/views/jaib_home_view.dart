import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/app_role_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/role_switcher_drawer.dart';
import '../../../domain/entities/wallet_account.dart';
import '../../../routes/app_pages.dart';
import '../controllers/wallet_controller.dart';

/// الشاشة الرئيسية لمحفظة "جيب" (Jaib) المطابقة للهوية البصرية المرفقة
/// مع دمج خدمة "مساعدك" داخل شبكة الخدمات والضمان الحي (Escrow).
class JaibHomeView extends GetView<WalletController> {
  const JaibHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      drawer: const RoleSwitcherDrawer(),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.jaibRed,
          backgroundColor: AppColors.surface,
          onRefresh: controller.refreshWallet,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    22, // مساحة مريحة أسفل شارة العرض التجريبي
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                  ),
                  child: _TopHeader(
                    onOpenDrawer: () => scaffoldKey.currentState?.openDrawer(),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: _PullToRefreshHint()),
              SliverToBoxAdapter(
                child: _WalletCardCarousel(controller: controller),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                  ),
                  child: _MusaedakPromoBanner(controller: controller),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                sliver: _ServicesGrid(controller: controller),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.xl,
                    AppSpacing.screenPadding,
                    100,
                  ),
                  child: _TransactionsSection(controller: controller),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuickActionSheet(context),
        elevation: 6,
        backgroundColor: AppColors.jaibRed,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.keyboard_double_arrow_up_rounded, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _JaibBottomBar(controller: controller),
    );
  }

  void _showQuickActionSheet(BuildContext context) {
    final roleCtrl = Get.find<AppRoleController>();
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'إجراءات سريعة — ${AppConstants.appName}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              tileColor: AppColors.surface,
              leading: const Icon(Icons.handyman_rounded),
              title: const Text('طلب فني عبر مساعدك'),
              subtitle: const Text(AppConstants.tagline),
              onTap: () {
                Get.back<void>();
                Get.toNamed(Routes.tradeSelection);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              tileColor: AppColors.surface,
              leading: const Icon(
                Icons.engineering_rounded,
                color: AppColors.helperModeAccent,
              ),
              title: const Text('التبديل إلى وضع المساعد (الفني)'),
              subtitle: const Text('استقبال الطلبات، إثبات الوصول وإرسال الفاتورة'),
              onTap: () {
                Get.back<void>();
                roleCtrl.switchToHelper();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              tileColor: AppColors.surface,
              leading: const Icon(
                Icons.badge_outlined,
                color: AppColors.escrowAmber,
              ),
              title: const Text('سجّل كمساعد (انضمام فني جديد)'),
              subtitle: const Text('التسجيل بالبطاقة والتزكية المهنية'),
              onTap: () {
                Get.back<void>();
                Get.toNamed(Routes.helperOnboarding);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مساء الخير',
                style: text.headlineSmall?.copyWith(
                  fontSize: 20,
                  height: 1.2,
                ),
              ),
              Text(
                AppConstants.demoCustomerName,
                style: text.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const RoleSwitcherPill(),
        const SizedBox(width: 8),
        _HeaderIconButton(
          icon: Icons.notifications_none_rounded,
          accentDot: true,
          onTap: () => Get.snackbar(
            'التنبيهات',
            'جميع حركات الضمان والطلبات محدّثة لحظياً',
            snackPosition: SnackPosition.BOTTOM,
          ),
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          icon: Icons.menu_rounded,
          onTap: onOpenDrawer,
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
    this.accentDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool accentDot;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.tile),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: AppColors.textPrimary, size: 21),
            if (accentDot)
              Positioned(
                bottom: 9,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.jaibRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PullToRefreshHint extends StatelessWidget {
  const _PullToRefreshHint();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'اسحب للأسفل للتحديث',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.keyboard_double_arrow_down_rounded,
            size: 14,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _WalletCardCarousel extends StatefulWidget {
  const _WalletCardCarousel({required this.controller});

  final WalletController controller;

  @override
  State<_WalletCardCarousel> createState() => _WalletCardCarouselState();
}

class _WalletCardCarouselState extends State<_WalletCardCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.78);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 190,
          child: PageView(
            controller: _pageController,
            onPageChanged: widget.controller.setCardIndex,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _MainJaibRedCard(controller: widget.controller),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _EscrowPeekCard(controller: widget.controller),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _PlatformLedgerPeekCard(controller: widget.controller),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Obx(() {
          final current = widget.controller.currentCardIndex.value;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final active = i == current;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active ? AppColors.jaibRed : AppColors.textMuted,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              );
            }),
          );
        }),
      ],
    );
  }
}

class _MainJaibRedCard extends StatelessWidget {
  const _MainJaibRedCard({required this.controller});

  final WalletController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.walletCardGradient,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        boxShadow: AppShadows.heroGlow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _JaibCardPatternPainter()),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'حساب',
                          style: text.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        Text(
                          'ريال يمني',
                          style: text.titleLarge?.copyWith(
                            color: Colors.white,
                            fontSize: 19,
                          ),
                        ),
                      ],
                    ),
                    const _JaibLogoBadge(),
                  ],
                ),
                const SizedBox(height: 10),
                Obx(() {
                  final hidden = controller.hideBalance.value;
                  final balance = controller.availableBalance;
                  return Text(
                    hidden ? '••••••' : Formatters.currency(balance, short: true),
                    style: text.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                      letterSpacing: hidden ? 3 : 0,
                    ),
                  );
                }),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() {
                      final escrow = controller.escrowBalance;
                      final hidden = controller.hideBalance.value;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: escrow > 0
                                ? AppColors.escrowAmber
                                : Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              size: 14,
                              color: escrow > 0
                                  ? AppColors.escrowAmber
                                  : Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'الضمان: ${hidden ? '•••' : Formatters.currency(escrow, short: true)}',
                              style: text.bodySmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    Obx(
                      () => InkWell(
                        onTap: controller.toggleBalanceVisibility,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            controller.hideBalance.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EscrowPeekCard extends StatelessWidget {
  const _EscrowPeekCard({required this.controller});

  final WalletController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: AppColors.escrowAmber.withValues(alpha: 0.35)),
      ),
      child: Obx(() {
        final escrow = controller.escrowBalance;
        final active = controller.latestActiveOrder;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'حساب الضمان (Escrow)',
                  style: text.titleMedium?.copyWith(color: AppColors.escrowAmber),
                ),
                const Icon(
                  Icons.lock_clock_rounded,
                  color: AppColors.escrowAmber,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              Formatters.currency(escrow),
              style: text.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              active != null
                  ? 'طلب نشط: ${active.trade.shortLabelAr} (${active.status.labelAr})'
                  : 'لا توجد مبالغ محجوزة في الضمان حالياً',
              style: text.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            if (active != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () => Get.toNamed(
                    Routes.activeOrderTracking,
                    arguments: active.id,
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: const Text('متابعة الطلب'),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _PlatformLedgerPeekCard extends StatelessWidget {
  const _PlatformLedgerPeekCard({required this.controller});

  final WalletController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: AppColors.outlineMuted.withValues(alpha: 0.4)),
      ),
      child: Obx(() {
        final l = controller.platformLedger.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('توزيع العمولات الحي', style: text.titleMedium),
            const SizedBox(height: 10),
            _MiniStat('حصة جيب (65%)', l?.jaibRevenue ?? 0, AppColors.jaibRedLight),
            const SizedBox(height: 6),
            _MiniStat('حصة AlphaOne (35%)', l?.alphaOneRevenue ?? 0, AppColors.info),
            const SizedBox(height: 6),
            _MiniStat('صندوق الطوارئ (2%)', l?.emergencyFund ?? 0, AppColors.success),
            const Spacer(),
            Text(
              'العمولة 10% على أجرة اليد فقط • قطع الغيار 0%',
              style: text.bodySmall?.copyWith(fontSize: 10.5),
            ),
          ],
        );
      }),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.amount, this.color);

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          Formatters.currency(amount, short: true),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _JaibLogoBadge extends StatelessWidget {
  const _JaibLogoBadge();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'جيب',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    height: 1.0,
                  ),
            ),
            Text(
              'Jaib',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
            ),
          ],
        ),
        const SizedBox(width: 6),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 2.2),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(14),
            ),
          ),
          child: const Center(
            child: CircleAvatar(radius: 3.5, backgroundColor: Colors.white),
          ),
        ),
      ],
    );
  }
}

/// زخرفة ربع دائرة منقطة مطابقة لبطاقة "جيب" الحمراء في الصورة المرفقة.
class _JaibCardPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width * 0.12, size.height * 0.96);
    for (var ring = 1; ring <= 4; ring++) {
      final radius = ring * 26.0;
      const dots = 12;
      for (var i = 0; i < dots; i++) {
        final angle = -math.pi * 0.5 + (i / dots) * math.pi * 0.65;
        final dx = center.dx + radius * math.cos(angle);
        final dy = center.dy + radius * math.sin(angle);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(dx, dy), width: 6, height: 6),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// بانر ترويجي مطابق في تدرجه وأبعاده لبانر "وقت الحساب مع أصحابك" في الصورة
/// ويبرز خدمة "مساعدك - خبيرك يوصلك، وتدفع من جيب".
class _MusaedakPromoBanner extends StatelessWidget {
  const _MusaedakPromoBanner({required this.controller});

  final WalletController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Obx(() {
      final active = controller.latestActiveOrder;
      return InkWell(
        onTap: () {
          if (active != null) {
            Get.toNamed(Routes.activeOrderTracking, arguments: active.id);
          } else {
            Get.toNamed(Routes.tradeSelection);
          }
        },
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: AppColors.promoBannerGradient,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: AppColors.jaibRed.withValues(alpha: 0.35),
              width: 0.9,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          active != null
                              ? 'لديك طلب جارٍ في مساعدك'
                              : 'مساعدك — صيانة بضمان جيب',
                          style: text.titleSmall?.copyWith(
                            color: AppColors.jaibRedLight,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      active != null
                          ? '${active.trade.shortLabelAr} • ${active.status.labelAr} — اضغط للمتابعة'
                          : AppConstants.tagline,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.jaibRed.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.jaibRed.withValues(alpha: 0.6),
                  ),
                ),
                child: const Icon(
                  Icons.handyman_rounded,
                  color: AppColors.jaibRedLight,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid({required this.controller});

  final WalletController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final activeOrder = controller.latestActiveOrder;
      final completedCount = controller.completedOrders.length;

      final items = <_ServiceTileData>[
        // الخدمات الأساسية المطابقة للصورة + خدمة "مساعدك" مدمجة بجانبها
        _ServiceTileData(
          label: 'مساعدك',
          icon: Icons.handyman_outlined,
          badgeText: 'جديد',
          highlight: true,
          onTap: () => Get.toNamed(Routes.tradeSelection),
        ),
        _ServiceTileData(
          label: 'تحويلات مالية',
          icon: Icons.swap_horiz_rounded,
          onTap: () => _comingSoon('تحويلات مالية'),
        ),
        _ServiceTileData(
          label: 'حوالات محلية',
          icon: Icons.send_to_mobile_outlined,
          onTap: () => _comingSoon('حوالات محلية'),
        ),
        _ServiceTileData(
          label: 'الشحن والسداد',
          icon: Icons.receipt_long_outlined,
          onTap: () => _comingSoon('الشحن والسداد'),
        ),
        _ServiceTileData(
          label: 'شراء أونلاين',
          icon: Icons.shopping_bag_outlined,
          onTap: () => _comingSoon('شراء أونلاين'),
        ),
        _ServiceTileData(
          label: 'دفع المشتريات',
          icon: Icons.storefront_outlined,
          onTap: () => _comingSoon('دفع المشتريات'),
        ),
        _ServiceTileData(
          label: 'سحب نقدي',
          icon: Icons.atm_rounded,
          onTap: () => _comingSoon('سحب نقدي'),
        ),
        _ServiceTileData(
          label: 'المدفوعات',
          icon: Icons.account_balance_wallet_outlined,
          onTap: () => _comingSoon('المدفوعات'),
        ),
        _ServiceTileData(
          label: 'خدمات ترفيه',
          icon: Icons.sports_esports_outlined,
          onTap: () => _comingSoon('خدمات ترفيه'),
        ),
        _ServiceTileData(
          label: 'جيبي',
          icon: Icons.shield_outlined,
          badgeText: 'جديد',
          onTap: () => _comingSoon('جيبي'),
        ),
        _ServiceTileData(
          label: 'طلبات مساعدك',
          icon: Icons.assignment_turned_in_outlined,
          badgeText: activeOrder != null
              ? 'نشط'
              : (completedCount > 0 ? '$completedCount' : null),
          badgeColor:
              activeOrder != null ? AppColors.escrowAmber : AppColors.success,
          onTap: () {
            if (activeOrder != null) {
              Get.toNamed(
                Routes.activeOrderTracking,
                arguments: activeOrder.id,
              );
            } else if (completedCount > 0) {
              Get.toNamed(
                Routes.completionWarranty,
                arguments: controller.completedOrders.first.id,
              );
            } else {
              Get.toNamed(Routes.tradeSelection);
            }
          },
        ),
        _ServiceTileData(
          label: 'سجّل كمساعد',
          icon: Icons.engineering_outlined,
          onTap: () => Get.toNamed(Routes.helperOnboarding),
        ),
      ];

      return SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.05,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _ServiceTile(data: items[index]),
          childCount: items.length,
        ),
      );
    });
  }

  void _comingSoon(String serviceName) {
    Get.snackbar(
      serviceName,
      'هذه الخدمة ضمن محاكاة واجهة محفظة جيب. جرّب خدمة "مساعدك" للعرض الحي.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

class _ServiceTileData {
  const _ServiceTileData({
    required this.label,
    required this.icon,
    required this.onTap,
    this.badgeText,
    this.badgeColor = AppColors.jaibRed,
    this.highlight = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? badgeText;
  final Color badgeColor;
  final bool highlight;
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.data});

  final _ServiceTileData data;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          border: data.highlight
              ? Border.all(
                  color: AppColors.jaibRed.withValues(alpha: 0.55),
                  width: 1,
                )
              : null,
        ),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      data.icon,
                      size: 28,
                      color: data.highlight
                          ? AppColors.jaibRedLight
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: data.highlight
                                ? FontWeight.w700
                                : FontWeight.w600,
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            if (data.badgeText != null)
              Positioned(
                top: 7,
                left: 7,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: data.badgeColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    data.badgeText!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TransactionsSection extends StatelessWidget {
  const _TransactionsSection({required this.controller});

  final WalletController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('العمليات', style: text.titleLarge),
        const SizedBox(height: AppSpacing.md),
        Obx(() {
          final txs = controller.transactions;
          if (txs.isEmpty) {
            return _TransactionTile(
              title: 'تحويل مشترك',
              subtitle: '(15:53) 15/12/2026',
              amount: -1500,
              icon: Icons.swap_horiz_rounded,
            );
          }
          return Column(
            children: txs
                .take(6)
                .map(
                  (tx) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _TransactionTile(
                      title: tx.description,
                      subtitle: Formatters.dateTime(tx.createdAt),
                      amount: tx.amount,
                      icon: _iconForType(tx.type),
                    ),
                  ),
                )
                .toList(),
          );
        }),
      ],
    );
  }

  IconData _iconForType(TransactionType type) => switch (type) {
        TransactionType.inspectionEscrowHold ||
        TransactionType.invoiceEscrowHold =>
          Icons.shield_outlined,
        TransactionType.escrowRefund => Icons.replay_rounded,
        _ => Icons.payments_outlined,
      };
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final int amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isCredit = amount > 0;
    final abs = amount.abs();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.textPrimary, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: text.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${isCredit ? '+' : '-'}${Formatters.amount(abs)} ر.ي',
            style: text.titleSmall?.copyWith(
              color: isCredit ? AppColors.success : AppColors.jaibRedLight,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _JaibBottomBar extends StatelessWidget {
  const _JaibBottomBar({required this.controller});

  final WalletController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final idx = controller.currentNavIndex.value;
      return BottomAppBar(
        color: AppColors.bottomNav,
        surfaceTintColor: Colors.transparent,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        height: 64,
        padding: EdgeInsets.zero,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'الرئيسية',
              active: idx == 0,
              onTap: () => controller.setNavIndex(0),
            ),
            _NavItem(
              icon: Icons.shopping_bag_rounded,
              label: 'الخدمات',
              active: idx == 1,
              onTap: () {
                controller.setNavIndex(1);
                Get.toNamed(Routes.tradeSelection);
              },
            ),
            const SizedBox(width: 48), // مساحة للزر الأحمر العائم
            _NavItem(
              icon: Icons.receipt_long_rounded,
              label: 'التقارير',
              active: idx == 2,
              onTap: () {
                controller.setNavIndex(2);
                final active = controller.latestActiveOrder;
                if (active != null) {
                  Get.toNamed(Routes.activeOrderTracking, arguments: active.id);
                } else if (controller.completedOrders.isNotEmpty) {
                  Get.toNamed(
                    Routes.completionWarranty,
                    arguments: controller.completedOrders.first.id,
                  );
                } else {
                  Get.snackbar(
                    'التقارير',
                    'لا توجد طلبات مساعدك بعد. ابدأ بطلب فني من قسم مساعدك.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              },
            ),
            _NavItem(
              icon: Icons.person_rounded,
              label: 'الملف',
              active: idx == 3,
              onTap: () {
                controller.setNavIndex(3);
                Get.find<AppRoleController>().toggleRole();
              },
            ),
          ],
        ),
      );
    });
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.jaibRed : AppColors.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontSize: 10.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
