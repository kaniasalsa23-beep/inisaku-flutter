class CurrencyRatesModel {
  final double usdInIdr;
  final double sgdInIdr;
  final double eurInIdr;
  final bool isLive;
  final DateTime updatedAt;

  const CurrencyRatesModel({
    required this.usdInIdr,
    required this.sgdInIdr,
    required this.eurInIdr,
    required this.isLive,
    required this.updatedAt,
  });

  static CurrencyRatesModel fallback() {
    return CurrencyRatesModel(
      usdInIdr: 16250,
      sgdInIdr: 12100,
      eurInIdr: 17600,
      isLive: false,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'usdInIdr': usdInIdr,
        'sgdInIdr': sgdInIdr,
        'eurInIdr': eurInIdr,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory CurrencyRatesModel.fromCache(Map<String, dynamic> json) {
    return CurrencyRatesModel(
      usdInIdr: (json['usdInIdr'] as num?)?.toDouble() ?? 16250,
      sgdInIdr: (json['sgdInIdr'] as num?)?.toDouble() ?? 12100,
      eurInIdr: (json['eurInIdr'] as num?)?.toDouble() ?? 17600,
      isLive: false,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
