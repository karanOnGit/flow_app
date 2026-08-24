enum PaymentType { card, applePay, googlePay, flowBalance, cash }

class PaymentMethod {
  final String id;
  final PaymentType type;
  final String title;
  final String subtitle;
  final String cardLast4;
  final String cardBrand; // 'visa', 'mastercard', 'amex'
  final bool isDefault;
  final double balance;

  const PaymentMethod({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.cardLast4 = '',
    this.cardBrand = 'visa',
    this.isDefault = false,
    this.balance = 0.0,
  });

  PaymentMethod copyWith({
    String? id,
    PaymentType? type,
    String? title,
    String? subtitle,
    String? cardLast4,
    String? cardBrand,
    bool? isDefault,
    double? balance,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      cardLast4: cardLast4 ?? this.cardLast4,
      cardBrand: cardBrand ?? this.cardBrand,
      isDefault: isDefault ?? this.isDefault,
      balance: balance ?? this.balance,
    );
  }
}
