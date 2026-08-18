
import 'package:json_annotation/json_annotation.dart';
part 'user_data.g.dart';
@JsonSerializable()
class UserData {
  String? SalespersonID;
  @JsonKey(defaultValue: '')
  String? SalespersonName;
  @JsonKey(defaultValue: '')
  String? ShowCustomerPhone;
  @JsonKey(defaultValue: false)
  bool isParentStaff;
  @JsonKey(name: 'installer_user', defaultValue: 0)
  int installerUser;

  UserData(
      this.SalespersonID,
      this.SalespersonName,
      this.ShowCustomerPhone,
      {this.isParentStaff = false,
      this.installerUser = 0});




  factory UserData.fromJson(Map<String,dynamic> json) => _$UserDataFromJson(json);
  Map<String,dynamic> toJson()=> _$UserDataToJson(this);

}