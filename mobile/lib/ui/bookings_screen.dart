import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/models.dart';
import '../state/bookings_state.dart';
import '../state/companions_state.dart';
import 'formatters.dart';
import 'review_dialog.dart';
import 'widgets.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BookingsState>();
    final companions = context.watch<CompanionsState>();
    if (state.loading && state.bookings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return ErrorView(message: state.error!, onRetry: () => context.read<BookingsState>().load());
    }
    if (state.bookings.isEmpty) {
      return const Center(child: Text('Aún no tienes reservas.'));
    }
    return RefreshIndicator(
      onRefresh: () => context.read<BookingsState>().load(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: state.bookings.length,
        itemBuilder: (_, i) {
          final b = state.bookings[i];
          final name = companions.byId(b.companionId)?.name ?? 'Acompañante #${b.companionId}';
          return _BookingCard(booking: b, companionName: name);
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.companionName});

  final Booking booking;
  final String companionName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(companionName, style: theme.textTheme.titleMedium)),
                Chip(label: Text(statusLabel(booking.status))),
              ],
            ),
            Text(serviceLabel(booking.serviceType)),
            Text('${formatDateTime(booking.bookingDate)} · ${booking.hours} h'),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => showReviewDialog(context, booking),
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text('Dejar reseña'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
