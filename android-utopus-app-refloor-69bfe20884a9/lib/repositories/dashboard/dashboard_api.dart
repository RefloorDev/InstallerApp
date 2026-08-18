

import 'package:reflore/common/utilites/logger.dart';
import 'package:reflore/model/checklist_data.dart';
import 'package:reflore/model/invoice_data.dart';

import '../../../model/base_response/request_response.dart';
import '../../../model/base_response/request_error.dart';
import '../../model/appointment_data.dart';
import '../../model/installer_ready_to_pay_data.dart';
import '../../model/staff_data.dart';
import '../../model/work_flow.dart';
import '../base/base_api_service.dart';
import '../end_point/end_point.dart';
import 'package:dio/dio.dart';


abstract class DashboardAPI{

  Future<RequestResponse<List<ChecklistData>>> getCheckList(String token, Map<String,dynamic> param);
  Future<RequestResponse<InvoiceData>> getInvoiceDetails(String token,Map<String,dynamic> param);
  Future<RequestResponse<InvoiceData>> sendInvoiceAmount(String token,Map<String,dynamic> param);


  Future<RequestResponse<List<AppointmentData>>> appointmentDetails(String token,Map<String,dynamic> param);
  Future<RequestResponse<AppointmentData>> confirmInstall(String token,Map<String,dynamic> param);
  Future<RequestResponse<List<dynamic>>> getReleasedInstallations(String token,Map<String,dynamic> param);
  Future<RequestResponse<AppointmentData>> confirmArrival(String token,Map<String,dynamic> param);
  Future<RequestResponse<AppointmentData>> imageUpload(String token,Map<String,dynamic> param,FormData farmDat);
  Future<RequestResponse<AppointmentData>> createInstallSummary(String token,Map<String,dynamic> param);
  Future<RequestResponse<WorkFlow>> lightCoWorkFlow(Map<String,dynamic> body,Map<String,dynamic> param);
  Future<RequestResponse<AppointmentData>> jobCompletionCertificate(Map<String,dynamic> body,Map<String,dynamic> param);

  Future<RequestResponse<dynamic>> submitPayApproval(String token, Map<String, dynamic> body, Map<String, dynamic> param);
  Future<RequestResponse<dynamic>> createReceiptAdjustment(String token, Map<String, dynamic> body, Map<String, dynamic> param);
  Future<RequestResponse<dynamic>> returningMaterial(String token, Map<String, dynamic> body, Map<String, dynamic> param);
  Future<RequestResponse<List<InstallerReadyToPayData>>> getInstallersReadyToPay(String installerId, Map<String, dynamic> param);
  Future<RequestResponse<List<InstallerReadyToPayData>>> getInstallersReadyToPayForInstallers(List<String> installerIds, Map<String, dynamic> param);
  Future<RequestResponse<List<StaffData>>> getStaff(String staffId, Map<String, dynamic> param);
  Future<RequestResponse<List<StaffData>>> getAllStaff(Map<String, dynamic> param);
  Future<RequestResponse<dynamic>> processCreditCardPayment(Map<String, dynamic> body, Map<String, dynamic> param);
  Future<RequestResponse<String>> authenticateForPayment(Map<String, String> formFields);
}
class DashboardService extends BaseAPIService implements DashboardAPI{
  DashboardService();

  @override
  Future<RequestResponse<List<AppointmentData>>> appointmentDetails(String token,Map<String,dynamic> param) {
    return make(RequestType.GET, EndPoints.appointmentDetails(token),params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        List dynamicList =
        result.data.map((c) => AppointmentData.fromJson(c)).toList();
        List<AppointmentData> appointments = List<AppointmentData>.from(dynamicList);
        return RequestResponse(data: appointments);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<List<ChecklistData>>> getCheckList(String token, Map<String,dynamic> param) {
    return make(RequestType.GET, EndPoints.getCheckList(token),params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        List dynamicList =
        result.data.map((c) => ChecklistData.fromJson(c)).toList();
        List<ChecklistData> appointments = List<ChecklistData>.from(dynamicList);
        return RequestResponse(data: appointments);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  Future<RequestResponse<InvoiceData>> getInvoiceDetails(String token,Map<String,dynamic> param) {
    return make(RequestType.GET, EndPoints.getInvoiceDetails(token),params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        return RequestResponse(data: InvoiceData.fromJson(result.data));
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  Future<RequestResponse<InvoiceData>> sendInvoiceAmount(String token,Map<String,dynamic> param) {
    return make(RequestType.POST, EndPoints.sendInvoiceAmount(token),params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        return RequestResponse(data: InvoiceData.fromJson(result.data));
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }



  @override
  Future<RequestResponse<AppointmentData>> confirmInstall(String token,Map<String,dynamic> param) {
    return make(RequestType.POST, EndPoints.confirmInstall(token),params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        var data=AppointmentData.fromJson(result.data);
        return RequestResponse(data: data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<List<dynamic>>> getReleasedInstallations(String token,Map<String,dynamic> param) {
    return make(RequestType.GET, EndPoints.getReleasedInstallations(token),params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        return RequestResponse(data: result.data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<AppointmentData>> confirmArrival(String token,Map<String,dynamic> param) {
    return make(RequestType.POST, EndPoints.confirmArrival(token),params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        var data=AppointmentData.fromJson(result.data);
        return RequestResponse(data: data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }


  @override
  Future<RequestResponse<AppointmentData>> imageUpload(String token, param,FormData farmDat) {
    return makeDio(RequestType.POST, EndPoints.imageUpload(token),params: param,body:farmDat,contentType: ContentType.multipart)
        .then((result) {
      if (result.data != null) {
        printLog("result.data", result.data);
        var data=AppointmentData.fromJson(result.data);
        return RequestResponse(data: data);
      } else {
        printLog("result.error", result.error);
        return RequestResponse(error: result.error);
      }
    });
  }


  @override
  Future<RequestResponse<AppointmentData>> createInstallSummary(String token,Map<String,dynamic> param) {
    return make(RequestType.POST, EndPoints.createInstallSummary(token),params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        var data=AppointmentData.fromJson(result.data);
        return RequestResponse(data: data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<WorkFlow>> lightCoWorkFlow(Map<String,dynamic> body,Map<String,dynamic> param) {
    return make(RequestType.POST, EndPoints.lightCoWorkFlow,params: param,body:body,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        var data=WorkFlow.fromJson(result.data);
        return RequestResponse(data: data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }




  @override
  Future<RequestResponse<AppointmentData>> jobCompletionCertificate(Map<String,dynamic> body,Map<String,dynamic> param) {
    return make(RequestType.POST, EndPoints.jobCompletionCertificate,body: body,params: param,contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        var data=AppointmentData.fromJson(result.data);
        return RequestResponse(data: data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<dynamic>> submitPayApproval(String token, Map<String, dynamic> body, Map<String, dynamic> param) {
    return make(RequestType.POST, EndPoints.submitPayApproval(token), body: body, params: param, contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        return RequestResponse(data: result.data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<dynamic>> createReceiptAdjustment(String token, Map<String, dynamic> body, Map<String, dynamic> param) {
    final cleanToken = token.replaceAll('/', '');
    final queryParams = {
      'instance': EndPoints.env,
      ...param,
    };
    printLog('createReceiptAdjustment token', cleanToken);
    printLog('createReceiptAdjustment body', body);
    printLog('createReceiptAdjustment params', queryParams);
    return make(RequestType.POST, EndPoints.createReceiptAdjustment(cleanToken), body: body, params: queryParams, contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        return RequestResponse(data: result.data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<dynamic>> returningMaterial(String token, Map<String, dynamic> body, Map<String, dynamic> param) {
    return make(RequestType.POST, EndPoints.returningMaterial(token), body: body, params: param, contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        return RequestResponse(data: result.data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<List<InstallerReadyToPayData>>> getInstallersReadyToPay(String installerId, Map<String, dynamic> param) {
    return make(RequestType.GET, EndPoints.installersReadyToPay(installerId), params: param, contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        List dynamicList = result.data.map((c) => InstallerReadyToPayData.fromJson(c)).toList();
        List<InstallerReadyToPayData> items = List<InstallerReadyToPayData>.from(dynamicList);
        return RequestResponse(data: items);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<List<InstallerReadyToPayData>>> getInstallersReadyToPayForInstallers(List<String> installerIds, Map<String, dynamic> param) {
    final Map<String, dynamic> mergedParams = Map<String, dynamic>.from(param)
      ..['installerIds'] = installerIds;
    return make(RequestType.GET, EndPoints.installersReadyToPayForInstallers, params: mergedParams, contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        List dynamicList = result.data.map((c) => InstallerReadyToPayData.fromJson(c)).toList();
        List<InstallerReadyToPayData> items = List<InstallerReadyToPayData>.from(dynamicList);
        return RequestResponse(data: items);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<List<StaffData>>> getStaff(String staffId, Map<String, dynamic> param) {
    return make(RequestType.GET, EndPoints.getStaff(staffId), params: param, contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        List dynamicList = (result.data as List).map((c) => StaffData.fromJson(c)).toList();
        return RequestResponse(data: List<StaffData>.from(dynamicList));
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<List<StaffData>>> getAllStaff(Map<String, dynamic> param) {
    return make(RequestType.GET, EndPoints.getAllStaff, params: param, contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        List dynamicList = (result.data as List).map((c) => StaffData.fromJson(c)).toList();
        return RequestResponse(data: List<StaffData>.from(dynamicList));
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<dynamic>> processCreditCardPayment(Map<String, dynamic> body, Map<String, dynamic> param) {
    return make(RequestType.POST, EndPoints.processCreditCardPayment, body: body, params: param.isNotEmpty ? param : null, contentType: ContentType.json)
        .then((result) {
      if (result.data != null) {
        return RequestResponse(data: result.data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }

  @override
  Future<RequestResponse<String>> authenticateForPayment(Map<String, String> formFields) {
    return make(RequestType.POST, EndPoints.paymentAuthenticate, body: formFields, contentType: ContentType.formUrlEncoded)
        .then((result) {
      if (result.data != null && result.data is Map) {
        final body = result.data as Map<String, dynamic>;
        if (body['result'] == 'Success' && body['values'] is List) {
          final values = body['values'] as List<dynamic>;
          if (values.isNotEmpty) {
            printLog('authenticateForPayment keys', (values[0] as Map).keys.toList());
            final entry = values[0] as Map<String, dynamic>;
            final token = entry['token'] ?? entry['SalespersonID'] ?? entry['salesperson_id'];
            if (token != null) {
              return RequestResponse<String>(data: token.toString());
            }
          }
        }
        final message = body['message']?.toString() ?? 'Authentication failed';
        return RequestResponse<String>(error: RequestError.singleMessage(message));
      }
      return RequestResponse<String>(error: result.error);
    });
  }
}