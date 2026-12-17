import 'package:get/get.dart';

import '../../../domain/repositories/order_repo.dart';
import '../../../domain/repositories/payment_gateway_repo.dart';
import '../../../domain/usecases/approve_and_fund_invoice.dart';
import '../../../domain/usecases/cancel_service_order.dart';
import '../../../domain/usecases/get_matched_helpers.dart';
import '../../../domain/usecases/hold_inspection_escrow.dart';
import '../../../domain/usecases/open_warranty_ticket.dart';
import '../../../domain/usecases/rate_completed_order.dart';
import '../controllers/customer_order_controller.dart';

class CustomerBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerOrderController>()) {
      Get.put(
        CustomerOrderController(
          getMatchedHelpers: Get.find<GetMatchedHelpers>(),
          holdInspectionEscrow: Get.find<HoldInspectionEscrow>(),
          approveAndFundInvoice: Get.find<ApproveAndFundInvoice>(),
          rejectInvoice: Get.find<RejectInvoice>(),
          closeAsInspectionOnly: Get.find<CloseAsInspectionOnly>(),
          cancelOrder: Get.find<CancelServiceOrder>(),
          rateOrder: Get.find<RateCompletedOrder>(),
          openWarrantyTicket: Get.find<OpenWarrantyTicket>(),
          orderRepo: Get.find<OrderRepository>(),
          paymentRepo: Get.find<PaymentGatewayRepository>(),
        ),
        permanent: true,
      );
    }
  }
}
