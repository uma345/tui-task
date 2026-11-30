// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'destinations_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DestinationsResponse _$DestinationsResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DestinationsResponse', json, ($checkedConvert) {
  final val = DestinationsResponse(
    $checkedConvert(
      'cities',
      (v) => (v as List<dynamic>)
          .map((e) => DestinationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});
