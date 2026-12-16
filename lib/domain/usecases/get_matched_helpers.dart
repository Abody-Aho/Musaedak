import '../../core/constants/app_constants.dart';
import '../../core/constants/trade_categories.dart';
import '../entities/helper_profile.dart';
import '../repositories/helper_repo.dart';

/// جلب أفضل 3-5 فنيين في التخصص مرتبين بخوارزمية الترتيب.
class GetMatchedHelpers {
  const GetMatchedHelpers(this._helperRepo);

  final HelperRepository _helperRepo;

  Future<List<RankedHelper>> call({
    required TradeCategory trade,
    String? customerDistrict,
    int limit = AppConstants.maxMatchedHelpers,
  }) =>
      _helperRepo.getRankedHelpers(
        trade: trade,
        customerDistrict: customerDistrict,
        limit: limit,
      );
}
