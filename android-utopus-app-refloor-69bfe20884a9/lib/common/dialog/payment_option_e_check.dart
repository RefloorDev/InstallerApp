import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reflore/common/button/my_button.dart';
import 'package:reflore/common/dialog/check_diagram_widget.dart';
import 'package:reflore/common/dialog/common_dialog.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:intl/intl.dart';
import 'package:reflore/common/utilites/common_data.dart';
import 'dart:io';
import 'package:reflore/common/load_container/load_container.dart';
import 'package:reflore/common/utilites/network_speed.dart';
import 'package:reflore/common/utilites/payment_jwt.dart';
import 'package:reflore/repositories/dashboard/dashboard_api.dart';
import 'package:reflore/repositories/end_point/end_point.dart';
import 'package:reflore/common/utilites/logger.dart';
import 'package:reflore/common/label/item_label_text.dart';
import 'package:reflore/common/utilites/reflore_colors.dart';
import 'package:reflore/common/utilites/strings.dart';
import 'package:reflore/model/appointment_data.dart';
import 'package:reflore/pages/installer/bloc/installer_bloc.dart';
import 'package:reflore/model/scanner_service.dart';
import 'package:reflore/model/cheque_data.dart';

Future paymentOptionECheckDialog(
  BuildContext context, {
  required String paymentMethod, // "E-Check"
  required AppointmentData data,
  required InstallerDetailsBloc bloc,
  required Function(bool isVerify) onClick,
}) {
  bool isProcessing = false;
  String? selectedAccountType;
  bool showCheckPreview = false;
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController routingNumberController = TextEditingController();
  final ValueNotifier<bool> isScanning = ValueNotifier(false);

  return showGeneralDialog(
    context: context,
    barrierColor: RefloreColors.app_bg,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, __, ___) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Scaffold(
            backgroundColor: RefloreColors.app_bg,
            appBar: AppBar(
              backgroundColor: RefloreColors.toolbarColor,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              title: ItemLabelText(
                text: paymentMethod,
                fontSize: 18.0,
                fontWight: FontWeight.w600,
                isFont: true,
                fontColor: Colors.white,
              ),
            ),
            body: LoaderContainer(
              stream: bloc.isLoading,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: RefloreColors.app_bg,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: RefloreColors.toolbarColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 25.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ItemLabelText(
                                  text: Strings.addECheckDetails,
                                  fontSize: 18.0,
                                  fontWight: FontWeight.w600,
                                  isFont: true,
                                  fontColor: Colors.white),
                              Row(
                                children: [
                                  ValueListenableBuilder<bool>(
                                    valueListenable: isScanning,
                                    builder: (context, scanning, _) {
                                      return GestureDetector(
                                        onTap: scanning
                                            ? null
                                            : () async {
                                                isScanning.value = true;

                                                final ChequeData result =
                                                    await ScannerService
                                                        .scanCheque();

                                                isScanning.value = false;

                                                if (result.isEmpty) return;

                                                accountNumberController.clear();
                                                routingNumberController.clear();

                                                if (result.account.isNotEmpty) {
                                                  accountNumberController.text =
                                                      result.account;
                                                }

                                                if (result.routing.isNotEmpty) {
                                                  routingNumberController.text =
                                                      result.routing;
                                                }
                                              },
                                        child: scanning
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white70,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.document_scanner_outlined,
                                                color: Colors.white70,
                                                size: 22,
                                              ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 10),
                                  GestureDetector(
                                    onTap: () => setState(
                                      () =>
                                          showCheckPreview = !showCheckPreview,
                                    ),
                                    child: const Icon(
                                      Icons.info,
                                      color: Colors.blue,
                                      size: 24,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (showCheckPreview) const CheckDiagramWidget(),
                          ItemLabelText(
                              text: Strings.accountType,
                              fontColor: Colors.white70,
                              fontSize: 14.0,
                              fontWight: FontWeight.w500),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 60,
                            child: DropdownButtonFormField<String>(
                              dropdownColor: RefloreColors.login_fields_color,
                              style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500),
                              icon: const Icon(Icons.keyboard_arrow_down,
                                  color: Colors.white),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: RefloreColors.login_fields_color,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 18),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: RefloreColors.login_border_color,
                                        width: 1.5),
                                    borderRadius: BorderRadius.circular(4)),
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: RefloreColors.login_border_color,
                                        width: 1),
                                    borderRadius: BorderRadius.circular(4)),
                                border: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: RefloreColors.login_border_color,
                                        width: 1),
                                    borderRadius: BorderRadius.circular(4)),
                              ),
                              hint: Text(Strings.select,
                                  style: GoogleFonts.inter(
                                      color: Colors.grey,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400)),
                              items: ['Checking', 'Savings']
                                  .map((type) => DropdownMenuItem<String>(
                                      value: type, child: Text(type)))
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  selectedAccountType = val;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          ItemLabelText(
                              text: Strings.bankAccountNumber,
                              fontColor: Colors.white70,
                              fontSize: 14.0,
                              fontWight: FontWeight.w500),
                          const SizedBox(height: 8),
                          _buildTextField(
                              controller: accountNumberController,
                              hint: '0000 0000 0000 0000',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(16),
                                _CardNumberFormatter()
                              ]),
                          const SizedBox(height: 20),
                          ItemLabelText(
                              text: Strings.routingNumber,
                              fontColor: Colors.white70,
                              fontSize: 14.0,
                              fontWight: FontWeight.w500),
                          const SizedBox(height: 8),
                          _buildTextField(
                              controller: routingNumberController,
                              hint: '000000000',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(9)
                              ]),
                          const SizedBox(height: 30),
                          GestureDetector(
                            onTap: () async {
                              if (isProcessing) return;
                              if (selectedAccountType == null) {
                                commonDialog(
                                    context,
                                    Strings.errSelectAccountType,
                                    Strings.ok,
                                    () {});
                                return;
                              }
                              if (accountNumberController.text
                                      .replaceAll(' ', '')
                                      .length <
                                  8) {
                                commonDialog(
                                    context,
                                    Strings.errEnterBankAccount,
                                    Strings.ok,
                                    () {});
                                return;
                              }
                              if (routingNumberController.text.trim().length <
                                  9) {
                                commonDialog(context, Strings.errEnterRouting,
                                    Strings.ok, () {});
                                return;
                              }

                              if (await CommonData.checkConnectivity() !=
                                  ConnectivityResult.none) {
                                isProcessing = true;
                                bloc.addIsLoading.add(true);

                                final rawAmount =
                                    data.balanceDue ?? data.laborBillAmount;
                                final double? amount = rawAmount != null
                                    ? double.tryParse(rawAmount.toString())
                                    : null;
                                if (amount == null || amount == 0.0) {
                                  isProcessing = false;
                                  bloc.addIsLoading.add(false);
                                  if (!context.mounted) return;
                                  commonDialog(
                                      context,
                                      'Payment amount is not available. Please contact support.',
                                      Strings.ok,
                                      () {});
                                  return;
                                }

                                final creds = await bloc.userDataStore
                                    ?.getLoginCredentials();
                                final userData =
                                    await bloc.userDataStore?.getUser();
                                if (creds == null) {
                                  isProcessing = false;
                                  bloc.addIsLoading.add(false);
                                  if (!context.mounted) return;
                                  commonDialog(
                                      context,
                                      'Session expired. Please log in again.',
                                      Strings.ok,
                                      () {});
                                  return;
                                }
                                final authResult = await DashboardService()
                                    .authenticateForPayment({
                                  'login': creds.email,
                                  'password': creds.password,
                                  'device_name':
                                      Platform.isIOS ? 'iPhone' : 'Android',
                                  'device_os': Platform.operatingSystemVersion,
                                  'app_version': '3.3.8',
                                  'device_reg_id': 'installer_app',
                                  'restrict_multi_lo': '1',
                                  'installer_user': '1',
                                });
                                if (authResult.data == null) {
                                  isProcessing = false;
                                  bloc.addIsLoading.add(false);
                                  if (!context.mounted) return;
                                  commonDialog(
                                      context,
                                      'try another after 5 min ',
                                      Strings.ok,
                                      () {});
                                  return;
                                }

                                final paymentSecret = buildPaymentSecret(
                                  paymentMethod: 'ach',
                                  amount: amount,
                                  bankAccountNumber: accountNumberController
                                      .text
                                      .replaceAll(' ', '')
                                      .trim(),
                                  bankRoutingNumber:
                                      routingNumberController.text.trim(),
                                  acctType: selectedAccountType == 'Checking'
                                      ? 'ECHK'
                                      : 'ESAV',
                                );
                                final networkSpeed =
                                    await measureNetworkSpeed();
                                final Map<String, dynamic> body = {
                                  'data': {
                                    'payment_method_secret': paymentSecret,
                                    'operation_mode': 'online',
                                    'appointment_id':
                                        data.appointmentId ?? data.id ?? '',
                                  },
                                  'network_strength': networkSpeed,
                                  'create_date':
                                      DateFormat('yyyy-MM-dd HH:mm:ss')
                                          .format(DateTime.now()),
                                  'token': authResult.data!,
                                  'decode_options': {'verify_signature': false},
                                };

                                DashboardService().processCreditCardPayment(
                                    body, {}).then((value) async {
                                  isProcessing = false;
                                  bloc.addIsLoading.add(false);
                                  if (value.data != null) {
                                    final result =
                                        value.data?['result']?.toString();
                                    final transactionId = value
                                            .data?['transaction_id']
                                            ?.toString() ??
                                        '';
                                    if (result == 'Success') {
                                      DashboardService()
                                          .createReceiptAdjustment(
                                        EndPoints.refloor_auth,
                                        {
                                          'Id': '',
                                          'SaleId': data.saleId ?? '',
                                          'Amount': amount,
                                          'AuthorizationCode': transactionId,
                                          'TypeDetail': 'E-Check',
                                          'Type': 'Deposit',
                                          'Received': DateFormat('yyyy-MM-dd')
                                              .format(DateTime.now()),
                                          'SalesAppProcessor': true,
                                          'Status': 'Pending - GM',
                                        },
                                        {},
                                      ).catchError((e) => printLog(
                                              'createReceiptAdjustment error',
                                              e));
                                      onClick(true);
                                      final paymentMessage =
                                          value.data?['message']?.toString() ??
                                              value.data?['payment_message']
                                                  ?.toString() ??
                                              '';
                                      await showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (ctx) => AlertDialog(
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                          contentPadding:
                                              const EdgeInsets.all(20),
                                          backgroundColor:
                                              RefloreColors.login_border_color,
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              ItemLabelText(
                                                text: paymentMessage.isNotEmpty
                                                    ? paymentMessage
                                                    : 'Payment Collected Successfully!',
                                                fontColor: Colors.white,
                                                fontSize: 14.0,
                                                fontWight: FontWeight.w700,
                                                isFont: true,
                                                textAlignment: TextAlign.center,
                                              ),
                                              const SizedBox(height: 30),
                                              GestureDetector(
                                                onTap: () => Navigator.pop(ctx),
                                                child: myButton(
                                                  width: MediaQuery.of(ctx)
                                                          .size
                                                          .width *
                                                      0.25,
                                                  height: 45,
                                                  child: Center(
                                                    child: ItemLabelText(
                                                      text: Strings.ok,
                                                      fontColor: Colors.white,
                                                      fontSize: 14.0,
                                                      fontWight:
                                                          FontWeight.w600,
                                                      isFont: true,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                      if (context.mounted) {
                                        Navigator.of(context).pop();
                                        Navigator.of(context).pop();
                                      }
                                    } else {
                                      if (!context.mounted) return;
                                      final msg = value.data?['message']
                                              ?.toString() ??
                                          'Payment failed. Please try again.';
                                      commonDialog(
                                          context, msg, Strings.ok, () {});
                                    }
                                  } else {
                                    if (!context.mounted) return;
                                    String err =
                                        'An error occurred while collecting payment';
                                    if (value.error != null) {
                                      if (value.error!.errors != null &&
                                          value.error!.errors!.isNotEmpty) {
                                        err = value.error!.errors![0].message ??
                                            err;
                                      } else if (value.error!.error != null) {
                                        err = value.error!.error!;
                                      }
                                    }
                                    commonDialog(
                                        context, err, Strings.ok, () {});
                                  }
                                });
                              } else {
                                if (!context.mounted) return;
                                commonDialog(context, 'No Internet Connection!',
                                    Strings.ok, () {});
                              }
                            },
                            child: myButton(
                                width: Get.width,
                                height: 57,
                                isChange: 0,
                                child: Center(
                                    child: ItemLabelText(
                                        text: Strings.collect,
                                        fontColor: Colors.white,
                                        fontSize: 18.0,
                                        fontWight: FontWeight.w600,
                                        isFont: true))),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _buildTextField({
  required TextEditingController controller,
  required String hint,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
}) {
  return SizedBox(
    height: 60,
    child: TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.inter(
          color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        filled: true,
        fillColor: RefloreColors.login_fields_color,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        focusedBorder: OutlineInputBorder(
          borderSide:
              BorderSide(color: RefloreColors.login_border_color, width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide:
              BorderSide(color: RefloreColors.login_border_color, width: 1),
          borderRadius: BorderRadius.circular(4),
        ),
        border: OutlineInputBorder(
          borderSide:
              BorderSide(color: RefloreColors.login_border_color, width: 1),
          borderRadius: BorderRadius.circular(4),
        ),
        hintText: hint,
        hintStyle: GoogleFonts.inter(
            color: Colors.grey, fontSize: 15, fontWeight: FontWeight.w400),
      ),
    ),
  );
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' ');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}
