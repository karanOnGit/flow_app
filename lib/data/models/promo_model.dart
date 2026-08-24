class PromoCode {
  final String id;
  final String code;
  final String title;
  final String description;
  final double? discountPercent; // e.g. 0.20 for 20% off
  final double? fixedDiscount; // e.g. $5.00 off
  final double maxDiscount;
  final double minSpend;
  final DateTime validUntil;
  final String tag;
  final bool isApplied;

  const PromoCode({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    this.discountPercent,
    this.fixedDiscount,
    this.maxDiscount = 15.0,
    this.minSpend = 10.0,
    required this.validUntil,
    this.tag = 'SPECIAL',
    this.isApplied = false,
  });

  double calculateDiscount(double subtotal) {
    if (subtotal < minSpend) return 0.0;
    if (discountPercent != null) {
      final discount = subtotal * discountPercent!;
      return discount > maxDiscount ? maxDiscount : discount;
    }
    if (fixedDiscount != null) {
      return fixedDiscount! > subtotal ? subtotal : fixedDiscount!;
    }
    return 0.0;
  }
}
