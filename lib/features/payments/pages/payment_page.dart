import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({
    super.key,
    required this.bookingId,
  });

  final String bookingId;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  static const _methods = [
    'Demo Visa / Credit Card',
    'Local Wallet',
    'Cash on Arrival',
  ];

  String _selectedMethod = _methods.first;
  bool _simulateFailure = false;
  bool _processing = false;
  PaymentRecord? _result;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final booking = state.bookings.cast<Booking?>().firstWhere(
          (item) => item?.id == widget.bookingId,
          orElse: () => null,
        );

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Payment')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: EmptyStateView(
            title: 'Booking not found',
            message: 'This booking could not be loaded.',
          ),
        ),
      );
    }

    final latestPayment = state.payments.cast<PaymentRecord?>().firstWhere(
          (item) => item?.bookingId == booking.id,
          orElse: () => null,
        );
    final paymentToDisplay = _result ?? latestPayment;

    return Scaffold(
      appBar: AppBar(title: const Text('Secure checkout')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Booking summary', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  ...booking.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(child: Text(item.title)),
                          Text(formatCurrency(item.totalPrice)),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 28),
                  Text(
                    'Total to pay: ${formatCurrency(booking.totalAmount)}',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Payment method', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ..._methods.map(
                    (method) => RadioListTile<String>(
                      value: method,
                      groupValue: _selectedMethod,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedMethod = value);
                        }
                      },
                      title: Text(method),
                    ),
                  ),
                  SwitchListTile(
                    value: _simulateFailure,
                    onChanged: (value) => setState(() => _simulateFailure = value),
                    title: const Text('Simulate failed payment'),
                    subtitle: const Text(
                      'Useful for testing the full demo flow, including error states.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _processing || booking.paymentStatus == PaymentStatus.success
                        ? null
                        : () async {
                            setState(() => _processing = true);
                            try {
                              final payment = await ref
                                  .read(appControllerProvider.notifier)
                                  .checkoutBooking(
                                    bookingId: booking.id,
                                    method: _selectedMethod,
                                    forceFailure: _simulateFailure,
                                  );
                              if (!mounted) {
                                return;
                              }
                              setState(() => _result = payment);
                            } catch (error) {
                              if (!mounted) {
                                return;
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    error.toString().replaceFirst('Exception: ', ''),
                                  ),
                                ),
                              );
                            } finally {
                              if (mounted) {
                                setState(() => _processing = false);
                              }
                            }
                          },
                    child: Text(
                      booking.paymentStatus == PaymentStatus.success
                          ? 'Payment completed'
                          : _processing
                              ? 'Processing...'
                              : 'Confirm and pay',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (paymentToDisplay != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InfoPill(
                      icon: paymentToDisplay.status == PaymentStatus.success
                          ? Icons.check_circle_rounded
                          : Icons.error_rounded,
                      label: paymentToDisplay.status.label,
                      backgroundColor: paymentToDisplay.status == PaymentStatus.success
                          ? const Color(0xFFE4F5EA)
                          : const Color(0xFFFDE7E7),
                      foregroundColor: paymentToDisplay.status == PaymentStatus.success
                          ? AppColors.olive
                          : Colors.redAccent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      paymentToDisplay.status == PaymentStatus.success
                          ? 'Receipt'
                          : 'Payment result',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text('Provider: ${paymentToDisplay.provider}'),
                    Text('Reference: ${paymentToDisplay.providerReference}'),
                    Text('Amount: ${formatCurrency(paymentToDisplay.amount)}'),
                    Text(
                      paymentToDisplay.paidAt != null
                          ? 'Paid on: ${formatLongDate(paymentToDisplay.paidAt!)}'
                          : 'No successful payment date yet',
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () => context.go('/bookings'),
                      child: const Text('View bookings'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
