import 'package:intl/intl.dart';

String formatRelativeTime(String isoString) {
  final dt = DateTime.parse(isoString).toLocal();
  final diff = DateTime.now().difference(dt);

  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes == 1) return '1 min ago';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours == 1) return '1 hour ago';
  if (diff.inHours < 24) return '${diff.inHours} hours ago';
  if (diff.inDays == 1) return 'yesterday';
  return '${diff.inDays} days ago';
}

String formatClockTime(String isoString) {
  final dt = DateTime.parse(isoString).toLocal();
  return DateFormat.jm().format(dt);
}
