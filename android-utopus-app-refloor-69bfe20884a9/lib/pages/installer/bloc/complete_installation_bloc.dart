import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:reflore/model/file_data.dart';
import 'package:rxdart/rxdart.dart';
import 'package:get/get.dart' hide FormData,MultipartFile;
import 'package:dio/dio.dart';
import '../../../app/arch/bloc_provider.dart';
import '../../../common/utilites/common_data.dart';
import '../../../common/utilites/logger.dart';
import '../../../manager/user_data_store/user_data_store.dart';
import '../../../model/appointment_data.dart';
import '../../../repositories/dashboard/dashboard_api.dart';
import '../../../repositories/end_point/end_point.dart';

typedef CompleteInstallationFactory = BlocProvider<CompleteInstallationBloc> Function(int type,  AppointmentData? appointmentData, List<FileData>? lastUpload,Function(List<FileData> list) onBack);
class CompleteInstallationBloc extends BlocBase {
  UserDataStore? userDataStore;
  AppointmentData? appointmentData;
  int? type;
  List<FileData>? lastUpload;
  Function(List<FileData> list)? onBack;
  final BehaviorSubject<bool> _isLoading = BehaviorSubject.seeded(false);
  final BehaviorSubject<bool> _isUploadAfter = BehaviorSubject.seeded(false);
  final BehaviorSubject<bool>  _valid = BehaviorSubject.seeded(false);
  final BehaviorSubject<List<FileData>> _uploadFiles = BehaviorSubject.seeded([]);
  BehaviorSubject<String> _errMsg = BehaviorSubject.seeded('');
  Stream<String> get errMsg => _errMsg;
  Sink<String> get addErrMsg =>_errMsg;
  Sink<bool> get addIsLoading  => _isLoading;
  Stream<bool> get isLoading  => _isLoading;
  Sink<bool> get addIsUploadAfter  => _isUploadAfter;
  Stream<bool> get isUploadAfter  => _isUploadAfter;
  Sink<List<FileData>> get addUploadFiles  => _uploadFiles;
  Stream<List<FileData>> get uploadFiles  => _uploadFiles;
  bool isUploadAfterCompleted=false;
  Function()? onMaterialsAnswered;
  CompleteInstallationBloc({this.userDataStore,this.type,this.appointmentData,this.lastUpload,this.onBack}){
    _setListeners();
  }

  _setListeners() {
    _uploadFiles.add(lastUpload!);


  }
  navigateData(List<FileData> imageFiles) async {
    if(await CommonData.checkConnectivity()!=ConnectivityResult.none) {
      _isLoading.add(true);
     /* FormData formData = FormData.fromMap({
        for(int i = 0; i < imageFiles.length; i++)
          "": await MultipartFile.fromFile(
              imageFiles[i].path, filename: imageFiles[i].path
              .split('/')
              .last),

        'type': 'after'
      });*/
      FormData formData = FormData();

      for (int i = 0; i < imageFiles.length; i++) {
        formData.files.add(MapEntry(
            '',
            await MultipartFile.fromFile(
              imageFiles[i].fileName!.path,
              filename: imageFiles[i].fileName!.path.split('/').last,
            )));
      }

      formData.fields.add(MapEntry('type', 'after'));
      printLog("formDataMap", formData.files);
      printLog("formDataMap", formData.fields);
      DashboardService().imageUpload(
          '${EndPoints.refloor_auth}${appointmentData!.id}/after',
       formData).then((value) {
              // {'instance': EndPoints.env}, formData).then((value) {
        _isLoading.add(false);
        printLog("Response", value.data);
        if (value.data != null) {
          _isUploadAfter.add(true);
          isUploadAfterCompleted=true;
          List<FileData> subImageFiles=[];
          for (int i = 0; i < imageFiles.length; i++) {
            subImageFiles.add(FileData(fileName: imageFiles[i].fileName,isClick: false,isUpload: true));
        }
          addUploadFiles.add(subImageFiles);
          _showReturnMaterialPopup();

          DashboardService().createInstallSummary(
              '${EndPoints.refloor_auth}${appointmentData!.id}',
              {'instance': EndPoints.env}).then((value) {
            _isLoading.add(false);
            if (value.data != null) {
            }});
        } else {
          if (value.error != null) {
            if (value.error!.errors != null) {
              if (value.error!.errors!.isNotEmpty) {
                _errMsg.add(value.error!.errors![0].message!);
                printLog("error message", value.error!.errors![0].message);
              }
            } else {
              _errMsg.add(value.error!.error!);
              printLog("error message", value.error!.error);
            }
          }
        }
      });
    }else{
      _errMsg.add('No Internet Connection!');
    }
  }

  void _showReturnMaterialPopup() {
    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFF586471),
        contentPadding: const EdgeInsets.all(20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Do you have any materials to return?',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      _showReturnMaterialInputDialog();
                    },
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: const Color(0xFF292562),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text('Yes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      onMaterialsAnswered?.call();
                    },
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text('No', style: TextStyle(color: const Color(0xFF292562), fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showReturnMaterialInputDialog() {
    final controller = TextEditingController();
    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFF586471),
        contentPadding: const EdgeInsets.all(20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Describe the materials to return',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter material description...',
                hintStyle: const TextStyle(color: Colors.white54),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.white54),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.white),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                if (controller.text.trim().isNotEmpty) {
                  Navigator.pop(ctx);
                  _submitReturnMaterial(controller.text.trim());
                }
              },
              child: Container(
                width: double.infinity,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFF292562),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text('Submit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitReturnMaterial(String materialText) {
    _isLoading.add(true);
    DashboardService().returningMaterial(
      EndPoints.refloor_auth,
      {'projectID': appointmentData!.projectId, 'returnedMaterial': materialText},
      {'instance': EndPoints.env},
    ).then((value) {
      _isLoading.add(false);
      onMaterialsAnswered?.call();
    });
  }
}