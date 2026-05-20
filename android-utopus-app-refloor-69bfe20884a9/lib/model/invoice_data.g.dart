// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvoiceData _$InvoiceDataFromJson(Map<String, dynamic> json) => InvoiceData(
      json['id'] as String?,
      json['projectId'] as String?,
      json['type'] as String?,
      json['customerName'] as String?,
      json['installationCrewName'] as String?,
      json['laborBillAmount'],
    );

Map<String, dynamic> _$InvoiceDataToJson(InvoiceData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'projectId': instance.projectId,
      'type': instance.type,
      'customerName': instance.customerName,
      'installationCrewName': instance.installationCrewName,
      'laborBillAmount': instance.laborBillAmount,
    };
