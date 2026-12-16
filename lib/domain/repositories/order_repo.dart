import '../entities/service_order.dart';

/// إدارة دورة حياة الطلب، الفواتير، وتذاكر الضمان.
abstract interface class OrderRepository {
  /// بث قائمة الطلبات عند كل تغيير (لمزامنة وضعي العميل والمساعد لحظياً).
  Stream<List<ServiceOrder>> watchOrders();

  Future<ServiceOrder> createOrder(ServiceOrder order);

  Future<ServiceOrder> updateOrder(ServiceOrder order);

  Future<ServiceOrder?> getOrderById(String orderId);

  Future<List<ServiceOrder>> getCustomerOrders(String customerId);

  Future<List<ServiceOrder>> getHelperOrders(String helperId);

  /// معرّف فريد لطلب جديد.
  String nextOrderId();

  /// معرّف فريد لفاتورة/تذكرة.
  String nextReferenceId(String prefix);
}
