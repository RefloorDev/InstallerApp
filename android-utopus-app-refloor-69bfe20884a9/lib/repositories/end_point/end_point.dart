class EndPoint {
  final String base;
  final String path;

  EndPoint({required this.base, required this.path});
}

class EndPoints {

  static String _devBase = "dev.myx.ac";
  static const String _odoostageBase = "odoostage.myx.ac";

  // prod myx.ac
  // dev https://dev.myx.ac/LighticoAPI

  static String get _base {return _devBase;}

  static const  _api = '/I360/';
  static const  _subApi = '/LighticoAPI/';
  static const  env = 'sandbox';
  static const refloor_auth='cmVmbG9vcmxsYy1XSDhaQjcuNjRXS09EOjE2MDczZmQ1LTE4M2QtNDQzNS04MTZjLWFhMGVmODNlY2ZkYw==/';


  //login user
  static EndPoint get login => _getEndPointWithPath('${_api}AuthenticateStaff');

  //GetAppointmentDetails
  static EndPoint  appointmentDetails(String token) => _getEndPointWithPath('${_api}GetAppointments/refloor_auth=$token');

  //GetInstallersReadyToPay
  static EndPoint installersReadyToPay(String installerId) =>
      _getEndPointWithPath('${_api}GetInstallersReadyToPay/refloor_auth=$refloor_auth$installerId');
  //confirm installation
  static EndPoint  confirmInstall(String token) => _getEndPointWithPath('${_api}ConfirmInstall/refloor_auth=$token');
  //confirm Arrival
  static EndPoint  confirmArrival(String token) => _getEndPointWithPath('${_api}ConfirmArrival/refloor_auth=$token');

  //imageUpload
  static EndPoint  imageUpload(String token) => _getEndPointWithPath('${_api}PhotoUpload/refloor_auth=$token');

  // SendInstallerText
  static EndPoint  sendInstallerText(String token) => _getEndPointWithPath('${_api}SendInstallerText/refloor_auth=$token');

  //Secondary (or more) phone number(s) of ICMs, Ops manager, field ops managers
  static EndPoint  getReleasedInstallations(String token) => _getEndPointWithPath('${_api}GetReleasedInstallations/refloor_auth=$token');

  //CreateInstallSummary
  static EndPoint  createInstallSummary(String token) => _getEndPointWithPath('${_api}CreateInstallSummary/refloor_auth=$token');
  //LighticoWorkflow
  static EndPoint get lightCoWorkFlow => _getEndPointWithPath('${_subApi}LighticoWorkflow');
  //JobCompletionCertificate
  static EndPoint get jobCompletionCertificate => _getEndPointWithPath('${_subApi}JobCompletionCertificate');
  // checklist Data
  static EndPoint  getCheckList(String token) => _getEndPointWithPath('${_api}GetArrivalCompletionChecklist/refloor_auth=$token');
  //Get InvoiceDetails
  static EndPoint  getInvoiceDetails(String token) => _getEndPointWithPath('${_api}GetInvoiceDetails/refloor_auth=$token');

  static EndPoint  sendInvoiceAmount(String token) => _getEndPointWithPath('${_api}UploadInstallerInvoice/refloor_auth=$token');

  static EndPoint  submitPayApproval(String token) => _getEndPointWithPath('${_api}SubmitPayApproval/refloor_auth=$token');

  static EndPoint  returningMaterial(String token) => _getEndPointWithPath('${_api}ReturningMaterial/refloor_auth=$token');

  static EndPoint  createReceiptAdjustment(String token) => _getEndPointWithPath('/SA/CreateReceiptAdjustment/refloor_auth=$token');

  // GetStaff — returns sub-staff where Parent_Staff__c = staffId
  static EndPoint  getStaff(String staffId) => _getEndPointWithPath('${_api}GetStaff/refloor_auth=$refloor_auth$staffId');

  static EndPoint get processCreditCardPayment => EndPoint(base: _odoostageBase, path: '/api/process_credit_card_payment');

  static EndPoint get paymentAuthenticate => EndPoint(base: _odoostageBase, path: '/api/authenticate');

  static EndPoint _getEndPointWithPath(String path) {
    return EndPoint(base: _base, path: path);
  }




  }
