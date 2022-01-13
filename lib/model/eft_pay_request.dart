class EFTPayRequest {
  const EFTPayRequest({
    required this.nodeId,
    required this.cashierLocale,
    required this.customerLocale,
    required this.transactionNumber,
    required this.merchantReference,
    required this.amount,
    required this.currencyCode,
  });

  final String amount;
  final String cashierLocale;
  final String currencyCode;
  final String customerLocale;
  final String merchantReference;
  final String nodeId;
  final String transactionNumber;

  Map toJson() => {
        'nodeId': nodeId,
        'cashierLocale': cashierLocale,
        'customerLocale': customerLocale,
        'transactionNumber': transactionNumber,
        'merchantReference': merchantReference,
        'amount': amount,
        'currencyCode': currencyCode,
      };
}
