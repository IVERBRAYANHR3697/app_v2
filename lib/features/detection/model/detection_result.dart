class DetectionResult {
  final int labelIndex;
  final String rawLabel;
  final String appLabel;
  final double probability;

  DetectionResult({
    required this.labelIndex,
    required this.rawLabel,
    required this.appLabel,
    required this.probability,
  });

  bool get isFirmaYSello => appLabel == 'STORE_BOTH';
  bool get isOnlyFirma => appLabel == 'ONLY_SIGNATURE';
  bool get isOnlySello => appLabel == 'ONLY_STAMP';
  bool get isBlanco => appLabel == 'NONE';
}
