class PeripheralAgentResponse {
  const PeripheralAgentResponse(
      {required this.peripheralId,
      required this.type,
      required this.status,
      required this.data});

  final String peripheralId;
  final String type;
  final String status;
  final String data;

  factory PeripheralAgentResponse.fromJson(Map<String, dynamic> json) {
    return PeripheralAgentResponse(
      peripheralId: (json['peripheralId']).toString(),
      type: (json['type']).toString(),
      status: (json['status']).toString(),
      data: (json['data']).toString(),
    );
  }
  Map toJson() => {
        'peripheralId': peripheralId,
        'type': type,
        'status': status,
        'data': data,
      };
}
