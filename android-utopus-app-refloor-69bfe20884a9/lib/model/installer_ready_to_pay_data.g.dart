// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'installer_ready_to_pay_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InstallerReadyToPayData _$InstallerReadyToPayDataFromJson(
        Map<String, dynamic> json) =>
    InstallerReadyToPayData(
      json['id'] as String?,
      json['installationCrewName'] as String?,
      json['installationCrewId'] as String?,
      json['saleId'] as String?,
      json['marketSegment'] as String?,
      json['correspondenceName'] as String?,
      json['type'] as String?,
      json['completedOn'] as String?,
      json['installerBalanceDue'],
      json['projectCoordinator2SchedulerName'] as String?,
      json['dateMarkedReadytoPay'] as String?,
      json['laborBill'] as String?,
    );

Map<String, dynamic> _$InstallerReadyToPayDataToJson(
        InstallerReadyToPayData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'installationCrewName': instance.installationCrewName,
      'installationCrewId': instance.installationCrewId,
      'saleId': instance.saleId,
      'marketSegment': instance.marketSegment,
      'correspondenceName': instance.correspondenceName,
      'type': instance.type,
      'completedOn': instance.completedOn,
      'installerBalanceDue': instance.installerBalanceDue,
      'projectCoordinator2SchedulerName':
          instance.projectCoordinator2SchedulerName,
      'dateMarkedReadytoPay': instance.dateMarkedReadytoPay,
      'laborBill': instance.laborBill,
    };
