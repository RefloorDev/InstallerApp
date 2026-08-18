import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:reflore/common/button/my_button.dart';
import 'package:reflore/common/dialog/common_dialog.dart';
import 'package:reflore/common/label/item_label_text.dart';
import 'package:reflore/common/utilites/common_data.dart';
import 'package:reflore/common/utilites/logger.dart';
import 'package:reflore/common/utilites/reflore_colors.dart';
import 'package:reflore/common/utilites/strings.dart';
import 'package:reflore/model/appointment_data.dart';
import 'package:reflore/pages/installer/bloc/installer_bloc.dart';
import 'dart:io';
import 'package:reflore/common/load_container/load_container.dart';
import 'package:reflore/common/utilites/network_speed.dart';
import 'package:reflore/common/utilites/payment_jwt.dart';
import 'package:reflore/repositories/dashboard/dashboard_api.dart';
import 'package:reflore/repositories/end_point/end_point.dart';

Future paymentOptionDetailsDialog(
  BuildContext context, {
  required String paymentMethod,
  required AppointmentData data,
  required InstallerDetailsBloc bloc,
  required Function(bool isVerify) onClick,
}) {
  bool isProcessing = false;

  return showGeneralDialog(
    context: context,
    barrierColor: RefloreColors.app_bg,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, __, ___) {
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 25.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ItemLabelText(
                        text: 'Collect $paymentMethod',
                        fontSize: 20.0,
                        fontWight: FontWeight.w600,
                        isFont: true,
                        fontColor: Colors.white,
                      ),
                      const SizedBox(height: 25),
                      GestureDetector(
                        onTap: () async {
                          if (isProcessing) return;

                          if (await CommonData.checkConnectivity() !=
                              ConnectivityResult.none) {
                            isProcessing = true;
                            bloc.addIsLoading.add(true);

                            final rawAmount = data.balanceDue ??
                                data.laborBillAmount ??
                                bloc.currentInvoiceAmount;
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

                            final creds =
                                await bloc.userDataStore?.getLoginCredentials();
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
                              commonDialog(context, 'try another after 5 min ',
                                  Strings.ok, () {});
                              return;
                            }

                            final paymentSecret = buildPaymentSecret(
                              paymentMethod: 'cash',
                              amount: amount,
                            );
                            final networkSpeed = await measureNetworkSpeed();
                            final body = {
                              'data': {
                                'payment_method_secret': paymentSecret,
                                'operation_mode': 'online',
                                'appointment_id':
                                    data.appointmentId ?? data.id ?? '',
                              },
                              'network_strength': networkSpeed,
                              'create_date': DateFormat('yyyy-MM-dd HH:mm:ss')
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
                                final transactionId =
                                    value.data?['transaction_id']?.toString() ??
                                        '';
                                if (result == 'Success') {
                                  DashboardService().createReceiptAdjustment(
                                    EndPoints.refloor_auth,
                                    {
                                      'Id': '',
                                      'SaleId': data.saleId ?? '',
                                      'Amount': amount,
                                      'AuthorizationCode': transactionId,
                                      'TypeDetail': 'Cash',
                                      'Type': 'Deposit',
                                      'Received': DateFormat('yyyy-MM-dd')
                                          .format(DateTime.now()),
                                      'SalesAppProcessor': true,
                                      'Status': 'Pending - GM',
                                    },
                                    {},
                                  ).catchError((e) => printLog(
                                      'createReceiptAdjustment error', e));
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
                                      contentPadding: const EdgeInsets.all(20),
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
                                                  fontWight: FontWeight.w600,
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
                                  final msg =
                                      value.data?['message']?.toString() ??
                                          'Payment failed. Please try again.';
                                  commonDialog(context, msg, Strings.ok, () {});
                                }
                              } else {
                                if (!context.mounted) return;
                                String err =
                                    'An error occurred while collecting payment';
                                if (value.error != null) {
                                  if (value.error!.errors != null &&
                                      value.error!.errors!.isNotEmpty) {
                                    err =
                                        value.error!.errors![0].message ?? err;
                                  } else if (value.error!.error != null) {
                                    err = value.error!.error!;
                                  }
                                }
                                commonDialog(context, err, Strings.ok, () {});
                              }
                            }).catchError((e) {
                              isProcessing = false;
                              bloc.addIsLoading.add(false);
                              printLog('cash payment error', e);
                              if (context.mounted) {
                                commonDialog(
                                    context,
                                    'An error occurred while collecting payment',
                                    Strings.ok,
                                    () {});
                              }
                            });
                          } else {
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
                              isFont: true,
                            ),
                          ),
                        ),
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
}
