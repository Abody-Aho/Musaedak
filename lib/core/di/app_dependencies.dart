import 'package:get/get.dart';

import '../../data/datasources/mock_jaib_escrow_ds.dart';
import '../../data/datasources/mock_orders_ds.dart';
import '../../data/datasources/mock_sanaa_helpers_ds.dart';
import '../../data/repositories_impl/helper_repo_impl.dart';
import '../../data/repositories_impl/jaib_api_payment_impl.dart';
import '../../data/repositories_impl/order_repo_impl.dart';
import '../../data/repositories_impl/payment_gateway_impl.dart';
import '../../domain/repositories/helper_repo.dart';
import '../../domain/repositories/order_repo.dart';
import '../../domain/repositories/payment_gateway_repo.dart';
import '../../domain/usecases/accept_service_order.dart';
import '../../domain/usecases/approve_and_fund_invoice.dart';
import '../../domain/usecases/cancel_service_order.dart';
import '../../domain/usecases/get_matched_helpers.dart';
import '../../domain/usecases/hold_inspection_escrow.dart';
import '../../domain/usecases/open_warranty_ticket.dart';
import '../../domain/usecases/rate_completed_order.dart';
import '../../domain/usecases/register_helper.dart';
import '../../domain/usecases/release_final_payout.dart';
import '../../domain/usecases/submit_itemized_invoice.dart';
import '../../domain/usecases/verify_arrival_otp.dart';
import '../config/app_config.dart';
import '../controllers/app_role_controller.dart';
import '../utils/otp_generator.dart';

/// حقن الاعتماديات المشتركة (Initial Binding).
///
/// مصادر البيانات والمستودعات وحالات الاستخدام **دائمة** ومشتركة بين
/// وضع العميل ووضع المساعد، كي يرى كل وضع تغييرات الآخر لحظياً أثناء العرض.
///
/// للانتقال من المحاكاة إلى Jaib API: استبدل سطر [PaymentGatewayRepository] فقط.
class AppDependencies extends Bindings {
  @override
  void dependencies() {
    // ── Data sources ──
    Get.put(MockJaibEscrowDataSource(), permanent: true);
    Get.put(MockSanaaHelpersDataSource(), permanent: true);
    Get.put(MockOrdersDataSource(), permanent: true);

    // ── Repositories ──
    Get.put<PaymentGatewayRepository>(
      AppConfig.isDemoMode
          ? PaymentGatewayImpl(Get.find<MockJaibEscrowDataSource>())
          : const JaibApiPaymentImpl(),
      permanent: true,
    );
    Get.put<HelperRepository>(
      HelperRepositoryImpl(Get.find<MockSanaaHelpersDataSource>()),
      permanent: true,
    );
    Get.put<OrderRepository>(
      OrderRepositoryImpl(Get.find<MockOrdersDataSource>()),
      permanent: true,
    );

    // ── Utils ──
    Get.put(OtpGenerator(), permanent: true);

    // ── Use cases ──
    final payment = Get.find<PaymentGatewayRepository>();
    final helpers = Get.find<HelperRepository>();
    final orders = Get.find<OrderRepository>();
    final otp = Get.find<OtpGenerator>();

    Get.put(GetMatchedHelpers(helpers), permanent: true);
    Get.put(
      HoldInspectionEscrow(
        paymentRepo: payment,
        orderRepo: orders,
        helperRepo: helpers,
        otpGenerator: otp,
      ),
      permanent: true,
    );
    Get.put(
      AcceptServiceOrder(
        orderRepo: orders,
        helperRepo: helpers,
        paymentRepo: payment,
      ),
      permanent: true,
    );
    Get.put(
      CancelServiceOrder(orderRepo: orders, paymentRepo: payment),
      permanent: true,
    );
    Get.put(
      VerifyArrivalOtp(orderRepo: orders, paymentRepo: payment),
      permanent: true,
    );
    Get.put(SubmitItemizedInvoice(orderRepo: orders), permanent: true);
    Get.put(
      ApproveAndFundInvoice(
        orderRepo: orders,
        paymentRepo: payment,
        otpGenerator: otp,
      ),
      permanent: true,
    );
    Get.put(RejectInvoice(orders), permanent: true);
    Get.put(
      CloseAsInspectionOnly(orderRepo: orders, paymentRepo: payment),
      permanent: true,
    );
    Get.put(
      ReleaseFinalPayout(
        orderRepo: orders,
        paymentRepo: payment,
        helperRepo: helpers,
      ),
      permanent: true,
    );
    Get.put(
      RateCompletedOrder(orderRepo: orders, helperRepo: helpers),
      permanent: true,
    );
    Get.put(RateCustomerByHelper(orders), permanent: true);
    Get.put(
      OpenWarrantyTicket(orderRepo: orders, otpGenerator: otp),
      permanent: true,
    );
    Get.put(RegisterHelper(helpers), permanent: true);

    // ── Global Role Switcher ──
    Get.put(
      AppRoleController(
        helperRepo: helpers,
        orderRepo: orders,
        escrowDs: Get.find<MockJaibEscrowDataSource>(),
        ordersDs: Get.find<MockOrdersDataSource>(),
        helpersDs: Get.find<MockSanaaHelpersDataSource>(),
      ),
      permanent: true,
    );
  }
}
