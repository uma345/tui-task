import 'package:json_annotation/json_annotation.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/destination_model.dart';

part 'destinations_response.g.dart';

@JsonSerializable(checked: true, createToJson: false)
class DestinationsResponse {
  const DestinationsResponse(this.cities);

  factory DestinationsResponse.fromJson(Map<String, dynamic> json) =>
      _$DestinationsResponseFromJson(json);

  final List<DestinationModel> cities;
}
