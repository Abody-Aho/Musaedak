import 'package:get/get.dart';

import '../../../core/controllers/app_role_controller.dart';
import '../../../domain/repositories/helper_repo.dart';
import '../../../domain/repositories/order_repo.dart';
import '../../../domain/repositories/payment_gateway_repo.dart';
import '../../../domain/usecases/accept_service_order.dart';
import '../../../domain/usecases/rate_completed_order.dart';
import '../../../domain/usecases/register_helper.dart';
import '../../../domain/usecases/release_final_payout.dart';
import '../../../domain/usecases/submit_itemized_invoice.dart';
import '../../../domain/usecases/verify_arrival_otp.dart';
import '../controllers/helper_dashboard_controller.dart';

class HelperBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HelperDashboardController>()) {
      Get.put(
        HelperDashboardController(
          acceptOrder: Get.find<AcceptServiceOrder>(),
          verifyArrivalOtp: Get.find<VerifyArrivalOtp>(),
          submitInvoice: Get.find<SubmitItemizedInvoice>(),
          releaseFinalPayout: Get.find<ReleaseFinalPayout>(),
          rateCustomer: Get.find<RateCustomerByHelper>(),
          registerHelper: Get.find<RegisterHelper>(),
          helperRepo: Get.find<HelperRepository>(),
          orderRepo: Get.find<OrderRepository>(),
          paymentRepo: Get.find<PaymentGatewayRepository>(),
          roleController: Get.find<AppRoleController>(),
        ),
        permanent: true,
      );
    }
  }
}
