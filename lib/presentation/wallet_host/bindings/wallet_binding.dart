import 'package:get/get.dart';

import '../../../domain/repositories/order_repo.dart';
import '../../../domain/repositories/payment_gateway_repo.dart';
import '../controllers/wallet_controller.dart';

class WalletBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<WalletController>()) {
      Get.put(
        WalletController(
          paymentRepo: Get.find<PaymentGatewayRepository>(),
          orderRepo: Get.find<OrderRepository>(),
        ),
        permanent: true,
      );
    }
  }
}
