class PeripheralAgentResponse {
  const PeripheralAgentResponse(
      {required this.type, required this.status, required this.data});

  final String type;
  final String status;
  final String data;

  factory PeripheralAgentResponse.fromJson(Map<String, dynamic> json) {
    return PeripheralAgentResponse(
      type: (json['type']).toString(),
      status: (json['status']).toString(),
      data: (json['data']).toString(),
    );
  }
}
