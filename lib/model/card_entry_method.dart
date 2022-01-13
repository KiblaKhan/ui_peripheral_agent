class CardEntryMethod {
  const CardEntryMethod._(this.method);

  final String method;

  @override
  String toString() => method;
  String toJson() => method;

  static const swipe = CardEntryMethod._('SWIPE');
  static const chip = CardEntryMethod._('CHIP');
  static const nfc = CardEntryMethod._('NFC');
  static const mobile = CardEntryMethod._('MOBILE');
  static const unknown = CardEntryMethod._('UNKNOWN');

  static const values = <CardEntryMethod>[
    swipe,
    chip,
    nfc,
    mobile,
    unknown,
  ];

  static CardEntryMethod fromJson(dynamic value) {
    if (value is String) {
      return values.firstWhere((state) => state.toString() == value);
    } else {
      return unknown;
    }
  }
}
