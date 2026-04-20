import 'dart:math';

import '../models/app_models.dart';

abstract class PaymentGateway {
  Future<PaymentRecord> pay({
    required Booking booking,
    required String method,
    bool forceFailure = false,
  });
}

class MockPaymentGateway implements PaymentGateway {
  @override
  Future<PaymentRecord> pay({
    required Booking booking,
    required String method,
    bool forceFailure = false,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 2));

    final success = !forceFailure;
    final random = Random();
    final paymentId =
        'pay-${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(9999)}';
    final reference =
        'MOCK-${DateTime.now().millisecondsSinceEpoch}-${random.nextInt(999)}';

    return PaymentRecord(
      id: paymentId,
      bookingId: booking.id,
      provider: 'MockPaymentGateway',
      providerReference: reference,
      amount: booking.totalAmount,
      currency: booking.currency,
      status: success ? PaymentStatus.success : PaymentStatus.failed,
      paidAt: success ? DateTime.now() : null,
      rawResponse: {
        'method': method,
        'booking_id': booking.id,
        'simulated': true,
        'message':
            success ? 'Payment confirmed in demo mode.' : 'Payment failed in demo mode.',
      },
    );
  }
}
