import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reflore/model/file_data.dart';
import 'package:rxdart/rxdart.dart';
import '../../../app/arch/bloc_provider.dart';
import '../../../common/dialog/common_dialog.dart';
import '../../../common/utilites/common_data.dart';
import '../../../common/utilites/logger.dart';
import '../../../common/utilites/reflore_colors.dart';
import '../../../common/utilites/strings.dart';
import '../../../manager/user_data_store/user_data_store.dart';
import '../../../model/appointment_data.dart';
import '../../../repositories/dashboard/dashboard_api.dart';
import '../../../repositories/end_point/end_point.dart';

typedef CompleteInstallationFactory = BlocProvider<CompleteInstallationBloc>
    Function(int type, AppointmentData? appointmentData,
        List<FileData>? lastUpload, Function(List<FileData> list) onBack);

class CompleteInstallationBloc extends BlocBase {
  UserDataStore? userDataStore;
  AppointmentData? appointmentData;
  int? type;
  List<FileData>? lastUpload;
  Function(List<FileData> list)? onBack;

  // Called by the UI in initState — fires when materials question is answered
  Function()? onMaterialsAnswered;

  final BehaviorSubject<bool> _isLoading = BehaviorSubject.seeded(false);
  final BehaviorSubject<bool> _isUploadAfter = BehaviorSubject.seeded(false);
  final BehaviorSubject<List<FileData>> _uploadFiles =
      BehaviorSubject.seeded([]);
  final BehaviorSubject<String> _errMsg = BehaviorSubject.seeded('');

  Stream<String> get errMsg => _errMsg;
  Sink<String> get addErrMsg => _errMsg;
  Sink<bool> get addIsLoading => _isLoading;
  Stream<bool> get isLoading => _isLoading;
  Sink<bool> get addIsUploadAfter => _isUploadAfter;
  Stream<bool> get isUploadAfter => _isUploadAfter;
  Sink<List<FileData>> get addUploadFiles => _uploadFiles;
  Stream<List<FileData>> get uploadFiles => _uploadFiles;

  bool isUploadAfterCompleted = false;

  CompleteInstallationBloc(
      {this.userDataStore,
      this.type,
      this.appointmentData,
      this.lastUpload,
      this.onBack}) {
    _uploadFiles.add(lastUpload!);
  }

  navigateData(List<FileData> imageFiles) async {
    if (await CommonData.checkConnectivity() != ConnectivityResult.none) {
      _isLoading.add(true);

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

      DashboardService()
          .imageUpload('${EndPoints.refloor_auth}${appointmentData!.id}/after',
              {'instance': EndPoints.env}, formData)
          .then((value) {
        _isLoading.add(false);
        printLog("Response", value.data);
        if (value.data != null) {
          _isUploadAfter.add(true);
          isUploadAfterCompleted = true;

          final subImageFiles = imageFiles
              .map((f) =>
                  FileData(fileName: f.fileName, isClick: false, isUpload: true))
              .toList();
          addUploadFiles.add(subImageFiles);

          _showReturnMaterialPopup();

          DashboardService()
              .createInstallSummary(
                  '${EndPoints.refloor_auth}${appointmentData!.id}',
                  {'instance': EndPoints.env})
              .then((value) {
            _isLoading.add(false);
          });
        } else {
          if (value.error != null) {
            if (value.error!.errors != null &&
                value.error!.errors!.isNotEmpty) {
              _errMsg.add(value.error!.errors![0].message!);
              printLog("error message", value.error!.errors![0].message);
            } else if (value.error!.error != null) {
              _errMsg.add(value.error!.error!);
              printLog("error message", value.error!.error);
            }
          }
        }
      });
    } else {
      _errMsg.add('No Internet Connection!');
    }
  }

  void _showReturnMaterialPopup() {
    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: RefloreColors.app_color,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Do you have any materials to return ?',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _submitReturnMaterial();
                      },
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(
                          color: RefloreColors.button_color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'Yes',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        onMaterialsAnswered?.call();
                      },
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'NO',
                            style: GoogleFonts.inter(
                              color: Colors.black87,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitReturnMaterial() {
    DashboardService()
        .returningMaterial(
            EndPoints.refloor_auth,
            {
              'projectId': appointmentData!.projectId,
              'returnedMaterial': 'Materials To Return',
            },
            {'instance': EndPoints.env})
        .then((value) {
      if (value.error != null) {
        printLog("returningMaterial error", value.error);
      }
    });
    onMaterialsAnswered?.call();
  }

}
