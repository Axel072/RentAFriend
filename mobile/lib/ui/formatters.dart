const serviceLabels = {
  'shopping': 'Compras',
  'weddings': 'Bodas',
  'events': 'Eventos',
  'language_practice': 'Práctica de idiomas',
};

const bookingStatusLabels = {
  'pending': 'Pendiente',
  'confirmed': 'Confirmada',
  'completed': 'Completada',
  'cancelled': 'Cancelada',
};

String serviceLabel(String service) => serviceLabels[service] ?? service;

String statusLabel(String status) => bookingStatusLabels[status] ?? status;

String two(int n) => n.toString().padLeft(2, '0');

String formatDate(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';

String formatDateTime(DateTime d) => '${formatDate(d)} ${two(d.hour)}:${two(d.minute)}';

String formatMoney(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '\$$buffer';
}
