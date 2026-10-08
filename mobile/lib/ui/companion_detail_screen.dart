import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/errors.dart';
import '../domain/models.dart';
import '../state/companions_state.dart';
import 'booking_form_screen.dart';
import 'formatters.dart';
import 'widgets.dart';

class CompanionDetailScreen extends StatefulWidget {
  const CompanionDetailScreen({super.key, required this.companion});

  final Companion companion;

  @override
  State<CompanionDetailScreen> createState() => _CompanionDetailScreenState();
}

class _CompanionDetailScreenState extends State<CompanionDetailScreen> {
  late Future<List<Review>> _reviews;

  @override
  void initState() {
    super.initState();
    _reviews = context.read<CompanionsState>().fetchReviews(widget.companion.userId);
  }

  void _reload() {
    setState(() {
      _reviews = context.read<CompanionsState>().fetchReviews(widget.companion.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.companion;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(c.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(c.name, style: theme.textTheme.headlineSmall),
          if (c.city != null) Text(c.city!, style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          if (c.bio != null && c.bio!.isNotEmpty) Text(c.bio!),
          const SizedBox(height: 12),
          Text('Idiomas: ${c.languages.join(', ')}'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [for (final s in c.services) Chip(label: Text(serviceLabel(s)))],
          ),
          const SizedBox(height: 8),
          Text('${formatMoney(c.hourlyRate)} por hora', style: theme.textTheme.titleMedium),
          const SizedBox(height: 24),
          Text('Reseñas', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          FutureBuilder<List<Review>>(
            future: _reviews,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                final message = snapshot.error is AppException
                    ? (snapshot.error as AppException).message
                    : 'No se pudieron cargar las reseñas.';
                return ErrorView(message: message, onRetry: _reload);
              }
              final reviews = snapshot.data!;
              if (reviews.isEmpty) return const Text('Aún no hay reseñas.');
              return Column(
                children: [
                  for (final r in reviews)
                    Card(
                      child: ListTile(
                        title: RatingStars(rating: r.rating),
                        subtitle: Text(
                          [
                            if (r.comment != null && r.comment!.isNotEmpty) r.comment!,
                            formatDate(r.createdAt),
                          ].join('\n'),
                        ),
                        isThreeLine: r.comment != null && r.comment!.isNotEmpty,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => BookingFormScreen(companion: c)),
            ),
            child: const Text('Reservar'),
          ),
        ),
      ),
    );
  }
}
