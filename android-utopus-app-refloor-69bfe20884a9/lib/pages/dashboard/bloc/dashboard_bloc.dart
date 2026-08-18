import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:reflore/common/utilites/common_data.dart';
import 'package:reflore/repositories/dashboard/dashboard_api.dart';
import 'package:reflore/repositories/end_point/end_point.dart';
import 'package:rxdart/rxdart.dart';

import '../../../app/arch/bloc_provider.dart';
import '../../../common/dialog/common_dialog.dart';
import '../../../common/utilites/logger.dart';
import '../../../common/utilites/strings.dart';
import '../../../manager/user_data_store/user_data_store.dart';
import '../../../model/appointment_data.dart';
import '../../../model/installer_ready_to_pay_data.dart';
import '../../../model/user_data.dart';

typedef DashboardFactory = BlocProvider<DashboardBloc> Function();
class DashboardBloc extends BlocBase {
  UserDataStore? userDataStore;

  final BehaviorSubject<bool> _isLoading = BehaviorSubject.seeded(false);
  final BehaviorSubject<List<AppointmentData>> _dashboardData = BehaviorSubject();
  final BehaviorSubject<List<InstallerReadyToPayData>> _readyToPayData = BehaviorSubject();
  final BehaviorSubject<bool>  _valid = BehaviorSubject.seeded(false);
  final BehaviorSubject<int>  _tabSelect = BehaviorSubject.seeded(0);
  final BehaviorSubject<bool> _isParentStaff = BehaviorSubject.seeded(false);
  BehaviorSubject<String> _errMsg = BehaviorSubject.seeded('');
  Stream<String> get errMsg => _errMsg;
  Stream<int> get tabSelect  => _tabSelect;
  Stream<bool> get isLoading  => _isLoading;
  Sink<int> get addTabSelect  => _tabSelect;
  Stream<List<AppointmentData>> get dashboardData  => _dashboardData;
  Sink<List<AppointmentData>> get addDashboardData  => _dashboardData;
  Stream<List<InstallerReadyToPayData>> get readyToPayData => _readyToPayData;
  Stream<bool> get isParentStaffStream => _isParentStaff;
  UserData? user;
  ConnectivityResult? connectivityResult;
  bool get isParentStaff => user?.isParentStaff ?? false;


  DashboardBloc({this.userDataStore}){
    _init();
  }

  _init() async {
    setListeners();
  }

  setListeners() async{
    user= await userDataStore!.getUser();
    _isParentStaff.add(user?.isParentStaff ?? false);
    if(await CommonData.checkConnectivity()==ConnectivityResult.none) {
      _errMsg.add('No Internet Connection!');
      _dashboardData.add([]);
    }else{
      _isLoading.add(true);

      if (_tabSelect.value == 2) {
        // Parent Staff Payment Eligibility: find this user's sub-crews via
        // GetStaff (records where parent_Staff__c == SalespersonID), then
        // fetch combined ready-to-pay items for the sub-crews AND the parent
        // themselves (the parent has their own jobs too, not just their crew's).
        DashboardService().getStaff(user!.SalespersonID!, {'instance': EndPoints.env}).then((staffResult) {
          final subCrewIds = (staffResult.data ?? [])
              .map((s) => s.id)
              .whereType<String>()
              .toList();
          final installerIds = {user!.SalespersonID!, ...subCrewIds}.toList();
          DashboardService().getInstallersReadyToPayForInstallers(installerIds, {'instance': EndPoints.env}).then((value) {
            _isLoading.add(false);
            if (value.data != null) {
              _readyToPayData.add(value.data!);
            } else {
              _readyToPayData.add([]);
              if (value.error != null) {
                if (value.error!.errors != null) {
                  if (value.error!.errors!.isNotEmpty) {
                    _errMsg.add(value.error!.errors![0].message!);
                  }
                } else {
                  _errMsg.add(value.error!.error!);
                }
              }
            }
          });
        });
      } else {
        final String token = '${EndPoints.refloor_auth}${user!.SalespersonID}';
        DashboardService().appointmentDetails(token, {'instance':EndPoints.env}).then((value){
          _isLoading.add(false);
          if(value.data!=null){
            _dashboardData.add(value.data!);
          }else{
            _dashboardData.add([]);
            if(value.error!=null){
              if( value.error!.errors!=null){
                if(value.error!.errors!.isNotEmpty){
                  _errMsg.add(value.error!.errors![0].message!);
                  printLog("error message", value.error!.errors![0].message);
                }
              }else{
                _errMsg.add(value.error!.error!);
                printLog("error message", value.error!.error);
              }
            }
          }
        });
      }
    }


  }
  confirmInstall(BuildContext context, AppointmentData appointmentData) async {

     if(await CommonData.checkConnectivity()!=ConnectivityResult.none){
        _isLoading.add(true);
        DashboardService().confirmInstall('${EndPoints.refloor_auth}${appointmentData.id}', {'instance':EndPoints.env}).then((value){
          _isLoading.add(false);
          if(value.data!=null){
            setListeners();
            commonDialog(context,Strings.thankMsg,Strings.ok,(){
            });
          }else{
            if( value.error!.errors!=null){
              if(value.error!.errors!.isNotEmpty){
                _errMsg.add(value.error!.errors![0].message!);
                printLog("error message", value.error!.errors![0].message);
              }
            }else{

              _errMsg.add(value.error!.error!);
              printLog("error message", value.error!.error);

            }

          }
        });
      }


  }

  submitPayApproval(BuildContext context, AppointmentData appointmentData, String status) async {
    if (await CommonData.checkConnectivity() != ConnectivityResult.none) {
      _isLoading.add(true);
      final String token = EndPoints.refloor_auth.replaceAll('/', '');
      final Map<String, dynamic> body = {
        'projectID': appointmentData.projectId,
        'pay_approved': status,
      };

      DashboardService().submitPayApproval(token, body, {'instance': EndPoints.env}).then((value) {
        _isLoading.add(false);
        if (value.error == null) {
          appointmentData.payApproved = status;
          if (_dashboardData.hasValue) {
            _dashboardData.add(List<AppointmentData>.from(_dashboardData.value));
          }
        } else {
          if (value.error!.errors != null) {
            if (value.error!.errors!.isNotEmpty) {
              _errMsg.add(value.error!.errors![0].message!);
              printLog("error message", value.error!.errors![0].message);
            }
          } else {
            _errMsg.add(value.error!.error ?? 'An error occurred');
            printLog("error message", value.error!.error);
          }
        }
      });
    } else {
      _errMsg.add('No Internet Connection!');
    }
  }



  submitReadyToPayApproval(BuildContext context, InstallerReadyToPayData item, String status) async {
    if (await CommonData.checkConnectivity() != ConnectivityResult.none) {
      _isLoading.add(true);
      final String token = EndPoints.refloor_auth.replaceAll('/', '');
      final Map<String, dynamic> body = {
        'projectID': item.id,
        'pay_approved': status,
      };
      DashboardService().submitPayApproval(token, body, {'instance': EndPoints.env}).then((value) {
        if (value.error == null) {
          setListeners();
        } else {
          _isLoading.add(false);
          if (value.error!.errors != null) {
            if (value.error!.errors!.isNotEmpty) {
              _errMsg.add(value.error!.errors![0].message!);
            }
          } else {
            _errMsg.add(value.error!.error ?? 'An error occurred');
          }
        }
      });
    } else {
      _errMsg.add('No Internet Connection!');
    }
  }

  navigateData(Map<String,dynamic> data){


  }
}