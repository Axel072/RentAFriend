import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/models.dart';
import '../state/companions_state.dart';
import 'companion_detail_screen.dart';
import 'formatters.dart';
import 'widgets.dart';

const _filters = <String?>[null, 'shopping', 'weddings', 'events', 'language_practice'];

class CompanionsScreen extends StatelessWidget {
  const CompanionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CompanionsState>();
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final f in _filters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f == null ? 'Todos' : serviceLabel(f)),
                    selected: state.service == f,
                    onSelected: (_) => context.read<CompanionsState>().load(service: f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: _body(context, state)),
      ],
    );
  }

  Widget _body(BuildContext context, CompanionsState state) {
    if (state.loading && state.companions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return ErrorView(
        message: state.error!,
        onRetry: () => context.read<CompanionsState>().load(keepFilter: true, service: state.service),
      );
    }
    if (state.companions.isEmpty) {
      return const Center(child: Text('No hay acompañantes para este servicio.'));
    }
    return RefreshIndicator(
      onRefresh: () => context.read<CompanionsState>().load(keepFilter: true),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        itemCount: state.companions.length,
        itemBuilder: (_, i) => _CompanionCard(companion: state.companions[i]),
      ),
    );
  }
}

class _CompanionCard extends StatelessWidget {
  const _CompanionCard({required this.companion});

  final Companion companion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => CompanionDetailScreen(companion: companion)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(radius: 28, child: Text(companion.name.substring(0, 1))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(companion.name, style: theme.textTheme.titleMedium),
                    if (companion.city != null) Text(companion.city!),
                    Text('Idiomas: ${companion.languages.join(', ')}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatMoney(companion.hourlyRate), style: theme.textTheme.titleMedium),
                  Text('por hora', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
