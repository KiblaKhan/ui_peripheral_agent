import 'card_entry_method.dart';

class AuthorizationDetail {
  const AuthorizationDetail({
    required this.cardNumber,
    required this.cardEntryMethod,
    required this.transactionNumber,
    required this.authorizationCode,
    required this.amountRequested,
    required this.currencyCodeRequested,
    required this.amountAuthorized,
    required this.currencyCodeAuthorized,
    required this.cardTypeUsed,
    required this.trainingMode,
    required this.offline,
    required this.attributes,
  });

  final String cardNumber;
  final CardEntryMethod cardEntryMethod;
  final String transactionNumber;
  final String authorizationCode;
  final num amountRequested;
  final String currencyCodeRequested;
  final num amountAuthorized;
  final String currencyCodeAuthorized;
  final String cardTypeUsed;
  final bool trainingMode;
  final bool offline;
  final Map<String, dynamic> attributes;

  factory AuthorizationDetail.fromJson(Map<String, dynamic> json) {
    return AuthorizationDetail(
      cardNumber: json['cardNumber'] as String,
      cardEntryMethod: CardEntryMethod.fromJson(json['cardEntryMethod']),
      transactionNumber: json['transactionNumber'] as String,
      authorizationCode: json['authorizationCode'] as String,
      amountRequested: (json['amountRequested']) ?? 0,
      currencyCodeRequested: json['currencyCodeRequested'] as String,
      amountAuthorized: (json['amountAuthorized']) ?? 0,
      currencyCodeAuthorized: json['currencyCodeAuthorized'] as String,
      cardTypeUsed: json['cardTypeUsed'] as String,
      trainingMode: json['trainingMode'],
      offline: json['offline'],
      attributes: json['attributes'],
    );
  }

  Map toJson() => {
        'cardNumber': cardNumber,
        'cardEntryMethod': cardEntryMethod.toString(),
        'transactionNumber': transactionNumber,
        'authorizationCode': authorizationCode,
        'amountRequested': amountRequested,
        'currencyCodeRequested': currencyCodeRequested,
        'amountAuthorized': amountAuthorized,
        'currencyCodeAuthorized': currencyCodeAuthorized,
        'cardTypeUsed': cardTypeUsed,
        'trainingMode': trainingMode,
        'offline': offline,
        'attributes': attributes,
      };
}
