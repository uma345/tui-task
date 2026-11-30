// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connections_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectionsResponse _$ConnectionsResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ConnectionsResponse', json, ($checkedConvert) {
      final val = ConnectionsResponse(
        $checkedConvert(
          'connections',
          (v) => (v as List<dynamic>)
              .map((e) => ConnectionModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });
