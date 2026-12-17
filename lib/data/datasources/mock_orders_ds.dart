import 'dart:async';

import '../../domain/entities/service_order.dart';
import '../models/service_order_model.dart';

/// مخزن الطلبات في الذاكرة (يحاكي قاعدة بيانات الخادم) بصيغة JSON.
///
/// مشترك بين وضع العميل ووضع المساعد، فأي تغيير يظهر فوراً في الوضع الآخر.
class MockOrdersDataSource {
  MockOrdersDataSource({this.latency = const Duration(milliseconds: 250)});

  final Duration latency;
  final Map<String, Map<String, dynamic>> _store = {};
  final StreamController<List<ServiceOrder>> _changes =
      StreamController<List<ServiceOrder>>.broadcast();
  int _orderCounter = 1000;
  int _refCounter = 0;

  Future<void> _simulateNetwork() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  List<ServiceOrder> get _snapshot {
    final list = _store.values.map(ServiceOrderModel.fromJson).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Stream<List<ServiceOrder>> watch() async* {
    yield _snapshot;
    yield* _changes.stream;
  }

  Future<List<ServiceOrder>> fetchAll() async => _snapshot;

  Future<ServiceOrder?> fetchById(String id) async {
    final json = _store[id];
    return json == null ? null : ServiceOrderModel.fromJson(json);
  }

  Future<ServiceOrder> save(ServiceOrder order) async {
    await _simulateNetwork();
    _store[order.id] = ServiceOrderModel.toJson(order);
    if (!_changes.isClosed) _changes.add(_snapshot);
    return order;
  }

  String nextOrderId() => 'MSD-${++_orderCounter}';

  String nextReferenceId(String prefix) =>
      '$prefix-${DateTime.now().millisecondsSinceEpoch % 100000}-${++_refCounter}';

  /// تصفير جميع الطلبات استعداداً لعرض حي جديد.
  void reset() {
    _store.clear();
    _orderCounter = 1000;
    _refCounter = 0;
    if (!_changes.isClosed) _changes.add(const []);
  }

  Future<void> dispose() => _changes.close();
}
