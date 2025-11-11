class HealthSafetyItem {
  final String activity;
  final String status;
  final String icon;
  final String severity;

  HealthSafetyItem({
    required this.activity,
    required this.status,
    required this.icon,
    required this.severity,
  });

  factory HealthSafetyItem.fromJson(Map<String, dynamic> json) {
    return HealthSafetyItem(
      activity: json['activity'] ?? '',
      status: json['status'] ?? '',
      icon: json['icon'] ?? '📍',
      severity: json['severity'] ?? 'neutral',
    );
  }
}