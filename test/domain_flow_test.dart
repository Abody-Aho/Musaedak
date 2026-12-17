import 'package:flutter_test/flutter_test.dart';
import 'package:musaedak/core/constants/app_constants.dart';
import 'package:musaedak/core/constants/trade_categories.dart';
import 'package:musaedak/core/utils/otp_generator.dart';
import 'package:musaedak/data/datasources/mock_jaib_escrow_ds.dart';
import 'package:musaedak/data/datasources/mock_orders_ds.dart';
import 'package:musaedak/data/datasources/mock_sanaa_helpers_ds.dart';
import 'package:musaedak/data/repositories_impl/helper_repo_impl.dart';
import 'package:musaedak/data/repositories_impl/order_repo_impl.dart';
import 'package:musaedak/data/repositories_impl/payment_gateway_impl.dart';
import 'package:musaedak/domain/entities/execution_invoice.dart';
import 'package:musaedak/domain/entities/helper_profile.dart';
import 'package:musaedak/domain/entities/service_order.dart';
import 'package:musaedak/domain/exceptions/musaedak_exception.dart';
import 'package:musaedak/domain/usecases/accept_service_order.dart';
import 'package:musaedak/domain/usecases/approve_and_fund_invoice.dart';
import 'package:musaedak/domain/usecases/get_matched_helpers.dart';
import 'package:musaedak/domain/usecases/hold_inspection_escrow.dart';
import 'package:musaedak/domain/usecases/open_warranty_ticket.dart';
import 'package:musaedak/domain/usecases/rate_completed_order.dart';
import 'package:musaedak/domain/usecases/release_final_payout.dart';
import 'package:musaedak/domain/usecases/submit_itemized_invoice.dart';
import 'package:musaedak/domain/usecases/verify_arrival_otp.dart';

void main() {
  late PaymentGatewayImpl payment;
  late HelperRepositoryImpl helpers;
  late OrderRepositoryImpl orders;
  late OtpGenerator otp;
  late DateTime now;

  DateTime clock() => now;

  setUp(() {
    now = DateTime(2026, 12, 16, 10);
    payment = PaymentGatewayImpl(MockJaibEscrowDataSource(latency: Duration.zero));
    helpers = HelperRepositoryImpl(MockSanaaHelpersDataSource(latency: Duration.zero));
    orders = OrderRepositoryImpl(MockOrdersDataSource(latency: Duration.zero));
    otp = OtpGenerator();
  });

  group('CommissionBreakdown', () {
    test('10% on labor only: 2% fund, net split 65/35, balanced', () {
      final c = SubmitItemizedInvoice.previewCommission(20000);
      expect(c.totalCommission, 2000);
      expect(c.emergencyFund, 400);
      expect(c.jaibShare, 1040);
      expect(c.alphaOneShare, 560);
      expect(c.helperNetLabor, 18000);
      expect(c.isBalanced, isTrue);
    });

    test('rounding stays balanced for odd amounts', () {
      for (final labor in [1, 7, 333, 12345, 99999]) {
        expect(SubmitItemizedInvoice.previewCommission(labor).isBalanced, isTrue);
      }
    });
  });

  test('OTP generator avoids weak codes', () {
    expect(OtpGenerator.isWeak('1111'), isTrue);
    expect(OtpGenerator.isWeak('1234'), isTrue);
    expect(OtpGenerator.isWeak('4321'), isTrue);
    for (var i = 0; i < 200; i++) {
      final code = otp.generateArrivalOtp();
      expect(code.length, 4);
      expect(OtpGenerator.isWeak(code), isFalse);
    }
  });

  test('ranking returns 3-5 helpers per trade, high in-app closure first', () async {
    final ranked = await GetMatchedHelpers(helpers)(trade: TradeCategory.electrical);
    expect(ranked.length, inInclusiveRange(3, 5));
    // وليد الذماري: تقييم 4.7 لكن 4 بلاغات تسرب ونسبة إغلاق 67% → يجب أن يكون الأخير.
    expect(ranked.last.helper.id, 'hlp-008');
    expect(ranked.first.isBoosted, isTrue);
    for (var i = 1; i < ranked.length; i++) {
      expect(ranked[i - 1].score >= ranked[i].score, isTrue);
    }
  });

  test('full two-stage escrow lifecycle', () async {
    const customerId = AppConstants.demoCustomerId;
    const helperId = 'hlp-005'; // في فترة التجربة (تبقّى طلب واحد)

    // ── المرحلة 1: حجز رسوم المعاينة ──
    var order = await HoldInspectionEscrow(
      paymentRepo: payment,
      orderRepo: orders,
      helperRepo: helpers,
      otpGenerator: otp,
      clock: clock,
    )(
      customerId: customerId,
      customerName: AppConstants.demoCustomerName,
      customerPhone: AppConstants.demoCustomerPhone,
      helperId: helperId,
      trade: TradeCategory.solarEnergy,
      issueDescription: 'البطاريات لا تشحن',
      district: 'مذبح',
    );

    var wallet = await payment.getCustomerWallet(customerId);
    expect(wallet.availableBalance, 150000 - 2500);
    expect(wallet.escrowBalance, 2500);
    expect(order.status, OrderStatus.awaitingAcceptance);
    expect(order.visibleHelperPhone, order.helperPhone); // كُشف الرقم بعد الحجز
    expect((await helpers.getHelperById(helperId))!.maskedPhone, '77*******');

    // ── قبول خلال 5 دقائق ──
    now = now.add(const Duration(minutes: 2));
    order = await AcceptServiceOrder(
      orderRepo: orders,
      helperRepo: helpers,
      paymentRepo: payment,
      clock: clock,
    )(orderId: order.id, helperId: helperId);
    expect(order.status, OrderStatus.accepted);

    // ── إثبات الوصول ──
    final verifyArrival =
        VerifyArrivalOtp(orderRepo: orders, paymentRepo: payment, clock: clock);
    await expectLater(
      verifyArrival(orderId: order.id, helperId: helperId, enteredOtp: '0000'),
      throwsA(isA<MusaedakException>()),
    );
    order = await verifyArrival(
      orderId: order.id,
      helperId: helperId,
      enteredOtp: order.arrivalOtp,
    );
    expect(order.status, OrderStatus.arrived);
    expect((await payment.getHelperWallet(helperId)).availableBalance, 2500);

    // ── المرحلة 2: الفاتورة المفصلة ──
    order = await SubmitItemizedInvoice(orderRepo: orders, clock: clock)(
      orderId: order.id,
      helperId: helperId,
      laborDescription: 'فحص وتبديل منظم الشحن',
      laborAmount: 20000,
      spareParts: const [SparePartItem(name: 'منظم شحن 60A', unitPrice: 35000)],
    );
    expect(order.invoice!.customerTotal, 55000);
    expect(order.invoice!.helperPayout, 18000 + 35000);

    order = await ApproveAndFundInvoice(
      orderRepo: orders,
      paymentRepo: payment,
      otpGenerator: otp,
      clock: clock,
    )(order.id);
    expect(order.status, OrderStatus.inProgress);
    expect(order.completionOtp, isNot(order.arrivalOtp));
    wallet = await payment.getCustomerWallet(customerId);
    expect(wallet.escrowBalance, 55000);

    // ── التسليم النهائي ──
    order = await ReleaseFinalPayout(
      orderRepo: orders,
      paymentRepo: payment,
      helperRepo: helpers,
      clock: clock,
    )(orderId: order.id, helperId: helperId, enteredOtp: order.completionOtp!);

    expect(order.status, OrderStatus.completed);
    expect(order.isWarrantyActive(now), isTrue);
    expect(order.warrantyExpiresAt, now.add(const Duration(days: 7)));

    wallet = await payment.getCustomerWallet(customerId);
    expect(wallet.escrowBalance, 0);
    expect(wallet.availableBalance, 150000 - 2500 - 55000);
    expect((await payment.getHelperWallet(helperId)).availableBalance,
        2500 + 18000 + 35000);

    final ledger = await payment.getPlatformLedger();
    expect(ledger.jaibRevenue, 1040);
    expect(ledger.alphaOneRevenue, 560);
    expect(ledger.emergencyFund, 400);
    expect(ledger.totalEscrowHeld, 0);

    // الفني أنهى فترة التجربة → مساعد موثوق
    final helper = await helpers.getHelperById(helperId);
    expect(helper!.status, HelperVerificationStatus.trusted);

    // ── تذكرة ضمان خلال 7 أيام → تنشئ زيارة ضمان مجانية (0 ر.ي) للعامل ──
    final warranty = OpenWarrantyTicket(orderRepo: orders, clock: clock);
    order = await warranty(orderId: order.id, description: 'عاد العطل');
    expect(order.hasOpenWarrantyTicket, isTrue);

    final helperOrders = await orders.getHelperOrders(helperId);
    final warrantyVisit =
        helperOrders.firstWhere((o) => o.orderKind == OrderKind.warrantyVisit);
    expect(warrantyVisit.inspectionFee, 0);
    expect(warrantyVisit.parentOrderId, order.id);
    expect(warrantyVisit.status, OrderStatus.awaitingAcceptance);

    // ── التقييم المتبادل (5 نجوم) ──
    order = await RateCompletedOrder(orderRepo: orders, helperRepo: helpers)(
      orderId: order.id,
      stars: 5,
    );
    expect(order.customerRating, 5);
    order = await RateCustomerByHelper(orders)(
      orderId: order.id,
      helperId: helperId,
      stars: 5,
    );
    expect(order.helperRatingForCustomer, 5);

    now = now.add(const Duration(days: 8));
    await expectLater(
      warranty(orderId: order.id, description: 'مرة أخرى'),
      throwsA(isA<MusaedakException>()),
    );
  });

  test('reject invoice and close as inspection-only keeps 2500 with helper',
      () async {
    const customerId = AppConstants.demoCustomerId;
    const helperId = 'hlp-001';

    var order = await HoldInspectionEscrow(
      paymentRepo: payment,
      orderRepo: orders,
      helperRepo: helpers,
      otpGenerator: otp,
      clock: clock,
    )(
      customerId: customerId,
      customerName: AppConstants.demoCustomerName,
      customerPhone: AppConstants.demoCustomerPhone,
      helperId: helperId,
      trade: TradeCategory.solarEnergy,
      issueDescription: 'الانفرتر يفصل',
      district: 'السبعين',
    );
    order = await AcceptServiceOrder(
      orderRepo: orders,
      helperRepo: helpers,
      paymentRepo: payment,
      clock: clock,
    )(orderId: order.id, helperId: helperId);
    order = await VerifyArrivalOtp(
      orderRepo: orders,
      paymentRepo: payment,
      clock: clock,
    )(orderId: order.id, helperId: helperId, enteredOtp: order.arrivalOtp);
    order = await SubmitItemizedInvoice(orderRepo: orders, clock: clock)(
      orderId: order.id,
      helperId: helperId,
      laborDescription: 'تبديل انفرتر',
      laborAmount: 30000,
      spareParts: const [],
    );

    order = await CloseAsInspectionOnly(
      orderRepo: orders,
      paymentRepo: payment,
    )(orderId: order.id);

    expect(order.status, OrderStatus.inspectionOnlyClosed);
    // العميل دفع رسوم المعاينة فقط (2,500) ولم يُخصم أي مبلغ للإصلاح.
    final custWallet = await payment.getCustomerWallet(customerId);
    expect(custWallet.availableBalance, 150000 - 2500);
    expect(custWallet.escrowBalance, 0);
    // العامل احتفظ برسوم المعاينة (2,500) تعويضاً عن حضوره.
    expect((await payment.getHelperWallet(helperId)).availableBalance, 2500);
  });

  test('acceptance window expiry refunds inspection fee', () async {
    final order = await HoldInspectionEscrow(
      paymentRepo: payment,
      orderRepo: orders,
      helperRepo: helpers,
      otpGenerator: otp,
      clock: clock,
    )(
      customerId: AppConstants.demoCustomerId,
      customerName: AppConstants.demoCustomerName,
      customerPhone: AppConstants.demoCustomerPhone,
      helperId: 'hlp-012',
      trade: TradeCategory.plumbing,
      issueDescription: 'تسريب مياه',
      district: 'حدة',
    );
    now = now.add(const Duration(minutes: 6));
    await expectLater(
      AcceptServiceOrder(
        orderRepo: orders,
        helperRepo: helpers,
        paymentRepo: payment,
        clock: clock,
      )(orderId: order.id, helperId: 'hlp-012'),
      throwsA(
        isA<MusaedakException>().having(
          (e) => e.code,
          'code',
          MusaedakErrorCode.acceptanceWindowExpired,
        ),
      ),
    );
    final wallet = await payment.getCustomerWallet(AppConstants.demoCustomerId);
    expect(wallet.availableBalance, 150000);
    expect(wallet.escrowBalance, 0);
    expect((await orders.getOrderById(order.id))!.status, OrderStatus.expired);
  });
}
