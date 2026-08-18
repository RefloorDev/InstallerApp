class StaffData {
  final String? id;
  final String? name;
  final String? parentStaffId;

  const StaffData({this.id, this.name, this.parentStaffId});

  factory StaffData.fromJson(Map<String, dynamic> json) => StaffData(
        id: json['id']?.toString(),
        name: json['name']?.toString(),
        parentStaffId: json['parent_Staff__c']?.toString(),
      );
}
