class PredictResult {
  final String label;
  final double pReal;
  final double pForge;
  final double thresholdUsed;
  final int tta;
  final int latencyMs;
  final String? error;

  PredictResult({
    required this.label,
    required this.pReal,
    required this.pForge,
    required this.thresholdUsed,
    required this.tta,
    required this.latencyMs,
    this.error,
  });

  factory PredictResult.fromJson(Map<String, dynamic> json) {
    return PredictResult(
      label: json['label'] ?? '',
      pReal: (json['p_real'] ?? 0).toDouble(),
      pForge: (json['p_forge'] ?? 0).toDouble(),
      thresholdUsed: (json['threshold_used'] ?? 0).toDouble(),
      tta: json['tta'] ?? 0,
      latencyMs: json['latency_ms'] ?? 0,
      error: json['error'],
    );
  }

  bool get isValid => label.toLowerCase() == 'real';
}
