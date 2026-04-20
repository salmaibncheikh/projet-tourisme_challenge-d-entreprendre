import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class BookingsPage extends ConsumerWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final bookings = state.bookings;

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(
            title: 'Booking history',
            subtitle:
                'Track draft bookings, payment progress, and confirmed travel purchases in one place.',
          ),
          const SizedBox(height: 18),
          if (bookings.isEmpty)
            EmptyStateView(
              title: 'No bookings yet',
              message:
                  'Create an itinerary or add bookable items to your cart to start your first reservation.',
              actionLabel: 'Open planner',
              onAction: () => context.go('/planner'),
            )
          else
            ...bookings.map(
              (booking) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _BookingCard(booking: booking),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final payment = state.payments.cast<PaymentRecord?>().firstWhere(
          (item) => item?.bookingId == booking.id,
          orElse: () => null,
        );

    final statusColor = switch (booking.status) {
      BookingStatus.confirmed => AppColors.olive,
      BookingStatus.pendingPayment => AppColors.terracotta,
      BookingStatus.cancelled => Colors.redAccent,
      BookingStatus.draft => AppColors.deepBlue,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Booking ${booking.id.split('-').last}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                InfoPill(
                  icon: Icons.verified_rounded,
                  label: booking.status.label,
                  backgroundColor: statusColor.withOpacity(0.14),
                  foregroundColor: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Created ${formatLongDate(booking.createdAt)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            ...booking.items.take(3).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(child: Text(item.title)),
                        Text(formatCurrency(item.totalPrice)),
                      ],
                    ),
                  ),
                ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Total ${formatCurrency(booking.totalAmount)}',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                if (payment != null)
                  Text(
                    'Ref ${payment.providerReference}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (booking.paymentStatus != PaymentStatus.success)
              FilledButton(
                onPressed: () => context.push('/payment/${booking.id}'),
                child: const Text('Complete payment'),
              )
            else
              OutlinedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Back to home'),
              ),
          ],
        ),
      ),
    );
  }
}
