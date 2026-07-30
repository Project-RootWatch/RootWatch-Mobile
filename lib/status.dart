class RiskStatus {
  final String level;
  final String label;
  const RiskStatus(this.level, this.label);
}

/// Mirrors the backend's placeholder threshold logic (routes/advisory.py
/// classify_status) so the header pill doesn't need its own network call.
/// Both sides get replaced by the LSTM risk output in a later step.
RiskStatus getRiskStatus(Map<String, dynamic>? current) {
  if (current == null) return const RiskStatus('good', 'Normal');
  final moisture = (current['soil_moisture'] as num).toDouble();
  if (moisture < 30) return const RiskStatus('warning', 'Caution');
  if (moisture > 75) return const RiskStatus('serious', 'Caution');
  return const RiskStatus('good', 'Normal');
}
