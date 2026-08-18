import 'package:json_annotation/json_annotation.dart';
part 'installer_ready_to_pay_data.g.dart';

@JsonSerializable()
class InstallerReadyToPayData {
  String? id;
  String? installationCrewName;
  String? installationCrewId;
  String? saleId;
  String? marketSegment;
  String? correspondenceName;
  String? type;
  String? completedOn;
  dynamic installerBalanceDue;
  String? projectCoordinator2SchedulerName;
  String? dateMarkedReadytoPay;
  String? laborBill;

  InstallerReadyToPayData(
    this.id,
    this.installationCrewName,
    this.installationCrewId,
    this.saleId,
    this.marketSegment,
    this.correspondenceName,
    this.type,
    this.completedOn,
    this.installerBalanceDue,
    this.projectCoordinator2SchedulerName,
    this.dateMarkedReadytoPay,
    this.laborBill,
  );

  factory InstallerReadyToPayData.fromJson(Map<String, dynamic> json) =>
      _$InstallerReadyToPayDataFromJson(json);
  Map<String, dynamic> toJson() => _$InstallerReadyToPayDataToJson(this);
}
