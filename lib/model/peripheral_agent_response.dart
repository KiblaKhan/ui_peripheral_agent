class PeripheralAgentResponse {
  const PeripheralAgentResponse(
      {required this.peripheralId,
      required this.responseType,
      required this.status,
      required this.data});

  final String peripheralId;
  final String responseType;
  final String status;
  final String data;

  factory PeripheralAgentResponse.fromJson(Map<String, dynamic> json) {
    return PeripheralAgentResponse(
      peripheralId: (json['peripheralId']).toString(),
      responseType: (json['responseType']).toString(),
      status: (json['status']).toString(),
      data: (json['data']).toString(),
    );
  }
  Map toJson() => {
        'peripheralId': peripheralId,
        'responseType': responseType,
        'status': status,
        'data': data,
      };
}
