import 'package:ui_peripheral_agent/model/authorization_detail.dart';

class EFTRefundRequest {
  const EFTRefundRequest({
    required this.originalAuthorizationDetails,
  });

  final AuthorizationDetail originalAuthorizationDetails;

  Map toJson() => {
        'originalAuthorizationDetails': originalAuthorizationDetails.toJson(),
      };
}
