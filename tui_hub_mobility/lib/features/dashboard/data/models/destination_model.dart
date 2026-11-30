import 'package:json_annotation/json_annotation.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/connection_model.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';

part 'destination_model.g.dart';

String? _optionalText(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

@JsonSerializable(checked: true, createToJson: false)
class DestinationModel {
  const DestinationModel({required this.name, this.imageUrl});

  factory DestinationModel.fromJson(Map<String, dynamic> json) =>
      _$DestinationModelFromJson(json);

  @JsonKey(fromJson: parseCityName)
  final String name;
  @JsonKey(fromJson: _optionalText)
  final String? imageUrl;

  Destination toDomain(Uri baseUrl) {
    final image = imageUrl;
    if (image == null) return Destination(name);

    final reference = Uri.tryParse(image);
    if (reference == null || reference.path.isEmpty) return Destination(name);

    final uri = baseUrl.resolveUri(reference);
    final supported =
        (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
    return Destination(name, image: supported ? uri : null);
  }
}
