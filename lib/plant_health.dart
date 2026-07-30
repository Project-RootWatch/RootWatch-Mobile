const Map<String, String> _diseaseLevels = {'none': 'good', 'mild': 'warning', 'severe': 'critical'};
const Map<String, String> _stressLevels = {'none': 'good', 'mild': 'warning', 'moderate': 'serious', 'severe': 'critical'};
const Map<String, String> _growthLevels = {'poor': 'serious', 'normal': 'good', 'vigorous': 'good'};

String diseaseLevel(String value) => _diseaseLevels[value] ?? 'good';
String stressLevel(String value) => _stressLevels[value] ?? 'good';
String growthLevel(String value) => _growthLevels[value] ?? 'good';

String overallScanLevel(Map<String, dynamic> scan) {
  final levels = [diseaseLevel(scan['disease']), stressLevel(scan['stress']), growthLevel(scan['growth'])];
  if (levels.contains('critical')) return 'critical';
  if (levels.contains('serious')) return 'serious';
  if (levels.contains('warning')) return 'warning';
  return 'good';
}

String capitalize(String word) => word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);
