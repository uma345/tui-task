// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'destination_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DestinationModel _$DestinationModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DestinationModel', json, ($checkedConvert) {
      final val = DestinationModel(
        name: $checkedConvert('name', (v) => parseCityName(v as String)),
        imageUrl: $checkedConvert('imageUrl', (v) => _optionalText(v)),
      );
      return val;
    });
