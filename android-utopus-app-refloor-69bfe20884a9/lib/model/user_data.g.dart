// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserData _$UserDataFromJson(Map<String, dynamic> json) => UserData(
      json['SalespersonID'] as String?,
      json['SalespersonName'] as String? ?? '',
      json['ShowCustomerPhone'] as String? ?? '',
      isParentStaff: json['isParentStaff'] as bool? ?? false,
      installerUser: (json['installer_user'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$UserDataToJson(UserData instance) => <String, dynamic>{
      'SalespersonID': instance.SalespersonID,
      'SalespersonName': instance.SalespersonName,
      'ShowCustomerPhone': instance.ShowCustomerPhone,
      'isParentStaff': instance.isParentStaff,
      'installer_user': instance.installerUser,
    };
