import '../../core/constants/app_constants.dart';
import '../../core/constants/trade_categories.dart';
import '../../core/utils/ranking_calculator.dart';
import '../../domain/entities/helper_profile.dart';
import '../../domain/exceptions/musaedak_exception.dart';
import '../../domain/repositories/helper_repo.dart';
import '../datasources/mock_sanaa_helpers_ds.dart';
import '../models/helper_profile_model.dart';

class HelperRepositoryImpl implements HelperRepository {
  HelperRepositoryImpl(
    this._ds, {
    RankingCalculator rankingCalculator = const RankingCalculator(),
  }) : _ranking = rankingCalculator;

  final MockSanaaHelpersDataSource _ds;
  final RankingCalculator _ranking;

  @override
  Future<List<HelperProfile>> getAllHelpers() => _ds.fetchAll();

  @override
  Future<HelperProfile?> getHelperById(String helperId) =>
      _ds.fetchById(helperId);

  @override
  Future<List<RankedHelper>> getRankedHelpers({
    required TradeCategory trade,
    String? customerDistrict,
    int limit = AppConstants.maxMatchedHelpers,
  }) async {
    final all = await _ds.fetchAll();
    final eligible = all.where(
      (h) =>
          h.trade == trade &&
          h.isAvailable &&
          (h.status == HelperVerificationStatus.trusted ||
              h.status == HelperVerificationStatus.probation),
    );

    final scored = eligible
        .map(
          (h) => (
            helper: h,
            breakdown: _ranking.calculate(
              h.toRankingMetrics(customerDistrict: customerDistrict),
            ),
          ),
        )
        .toList()
      ..sort((a, b) => b.breakdown.total.compareTo(a.breakdown.total));

    return [
      for (var i = 0; i < scored.length && i < limit; i++)
        RankedHelper(
          helper: scored[i].helper,
          rank: i + 1,
          breakdown: scored[i].breakdown,
        ),
    ];
  }

  @override
  Future<HelperProfile> submitApplication(HelperApplication app) async {
    final model = HelperProfileModel(
      id: _ds.nextHelperId(),
      fullName: app.fullName.trim(),
      trade: app.trade,
      district: app.district,
      phoneNumber: app.phoneNumber.trim(),
      nationalIdNumber: app.nationalIdNumber.trim(),
      endorsement: ProfessionalEndorsement(
        source: app.endorsementSource,
        details: app.endorsementDetails,
      ),
      // في النموذج الأولي يُقبل الطلب مباشرة ويدخل فترة التجربة.
      status: HelperVerificationStatus.probation,
      rating: 0,
      ratingsCount: 0,
      acceptedOrders: 0,
      closedInAppOrders: 0,
      cancelledOrders: 0,
      leakageReports: 0,
      avgResponseMinutes: 2.5,
      yearsOfExperience: app.yearsOfExperience,
      joinedAt: DateTime.now(),
      portfolioImages: app.portfolioImagePaths,
      bio: app.bio,
    );
    return _ds.upsert(model);
  }

  @override
  Future<HelperProfile> recordAcceptedOrder(String helperId) async {
    final h = await _require(helperId);
    return _save(h.copyWith(acceptedOrders: h.acceptedOrders + 1));
  }

  @override
  Future<HelperProfile> recordClosedOrder(String helperId) async {
    final h = await _require(helperId);
    var updated = h.copyWith(closedInAppOrders: h.closedInAppOrders + 1);
    if (h.isOnProbation) {
      final done = h.completedProbationOrders + 1;
      updated = updated.copyWith(
        completedProbationOrders: done,
        status: done >= AppConstants.probationOrdersCount
            ? HelperVerificationStatus.trusted
            : HelperVerificationStatus.probation,
      );
    }
    return _save(updated);
  }

  @override
  Future<HelperProfile> addRating(String helperId, int stars) async {
    final h = await _require(helperId);
    final count = h.ratingsCount + 1;
    final avg = (h.rating * h.ratingsCount + stars) / count;
    return _save(
      h.copyWith(
        rating: double.parse(avg.toStringAsFixed(2)),
        ratingsCount: count,
      ),
    );
  }

  Future<HelperProfile> _require(String id) async {
    final h = await _ds.fetchById(id);
    if (h == null) {
      throw const MusaedakException(
        MusaedakErrorCode.helperNotFound,
        'المساعد غير موجود',
      );
    }
    return h;
  }

  Future<HelperProfile> _save(HelperProfile h) =>
      _ds.upsert(HelperProfileModel.fromEntity(h));
}
