import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/errors.dart';
import '../domain/models.dart';
import '../state/bookings_state.dart';
import 'formatters.dart';
import 'widgets.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, required this.companion});

  final Companion companion;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  late String _service = widget.companion.services.first;
  DateTime? _date;
  TimeOfDay? _time;
  int _hours = 1;
  bool _submitting = false;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    if (_date == null || _time == null) {
      showError(context, 'Selecciona la fecha y la hora.');
      return;
    }
    final when = DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
    if (!when.isAfter(DateTime.now())) {
      showError(context, 'La fecha y hora deben ser futuras.');
      return;
    }
    setState(() => _submitting = true);
    final bookings = context.read<BookingsState>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await bookings.create(
        companionId: widget.companion.userId,
        serviceType: _service,
        bookingDate: when,
        hours: _hours,
      );
      navigator.popUntil((route) => route.isFirst);
      messenger.showSnackBar(const SnackBar(content: Text('Reserva creada correctamente.')));
    } on AppException catch (e) {
      if (mounted && e is! UnauthorizedException) showError(context, e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.companion;
    final total = c.hourlyRate * _hours;
    return Scaffold(
      appBar: AppBar(title: Text('Reservar con ${c.name}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _service,
            decoration: const InputDecoration(
                labelText: 'Tipo de servicio', border: OutlineInputBorder()),
            items: [
              for (final s in c.services) DropdownMenuItem(value: s, child: Text(serviceLabel(s))),
            ],
            onChanged: (v) => setState(() => _service = v ?? _service),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(_date == null ? 'Elegir fecha' : formatDate(_date!)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickTime,
            icon: const Icon(Icons.access_time),
            label: Text(_time == null ? 'Elegir hora' : _time!.format(context)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: Text('Número de horas')),
              IconButton(
                onPressed: _hours > 1 ? () => setState(() => _hours--) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$_hours', style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                onPressed: _hours < 12 ? () => setState(() => _hours++) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Total estimado: ${formatMoney(total)}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Confirmar reserva'),
          ),
        ],
      ),
    );
  }
}
