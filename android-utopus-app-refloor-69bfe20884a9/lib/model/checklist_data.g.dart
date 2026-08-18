// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChecklistData _$ChecklistDataFromJson(Map<String, dynamic> json) =>
    ChecklistData(
      json['name'] as String?,
      json['arrival_Or_Completion'] as String?,
      json['isCheck'] as bool? ?? false,
    );

Map<String, dynamic> _$ChecklistDataToJson(ChecklistData instance) =>
    <String, dynamic>{
      'name': instance.name,
      'arrival_Or_Completion': instance.arrival_Or_Completion,
      'isCheck': instance.isCheck,
    };
