import '../../domain/entities/service_order.dart';
import '../../domain/repositories/order_repo.dart';
import '../datasources/mock_orders_ds.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._ds);

  final MockOrdersDataSource _ds;

  @override
  Stream<List<ServiceOrder>> watchOrders() => _ds.watch();

  @override
  Future<ServiceOrder> createOrder(ServiceOrder order) => _ds.save(order);

  @override
  Future<ServiceOrder> updateOrder(ServiceOrder order) => _ds.save(order);

  @override
  Future<ServiceOrder?> getOrderById(String orderId) => _ds.fetchById(orderId);

  @override
  Future<List<ServiceOrder>> getCustomerOrders(String customerId) async =>
      (await _ds.fetchAll()).where((o) => o.customerId == customerId).toList();

  @override
  Future<List<ServiceOrder>> getHelperOrders(String helperId) async =>
      (await _ds.fetchAll()).where((o) => o.helperId == helperId).toList();

  @override
  String nextOrderId() => _ds.nextOrderId();

  @override
  String nextReferenceId(String prefix) => _ds.nextReferenceId(prefix);
}
