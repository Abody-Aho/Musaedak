import 'package:flutter/material.dart';

import '../constants/trade_categories.dart';
import '../theme/app_colors.dart';

/// ربط التخصصات بأيقونات وألوان العرض (في طبقة الواجهة فقط).
extension TradeCategoryUi on TradeCategory {
  IconData get icon => switch (this) {
        TradeCategory.solarEnergy => Icons.solar_power_rounded,
        TradeCategory.electrical => Icons.electrical_services_rounded,
        TradeCategory.plumbing => Icons.plumbing_rounded,
      };

  Color get accentColor => switch (this) {
        TradeCategory.solarEnergy => AppColors.escrowAmber,
        TradeCategory.electrical => AppColors.jaibRedLight,
        TradeCategory.plumbing => AppColors.info,
      };
}
