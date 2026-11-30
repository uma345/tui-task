import 'package:json_annotation/json_annotation.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/connection_model.dart';

part 'connections_response.g.dart';

@JsonSerializable(checked: true, createToJson: false)
class ConnectionsResponse {
  const ConnectionsResponse(this.connections);

  factory ConnectionsResponse.fromJson(Map<String, dynamic> json) =>
      _$ConnectionsResponseFromJson(json);

  final List<ConnectionModel> connections;
}
