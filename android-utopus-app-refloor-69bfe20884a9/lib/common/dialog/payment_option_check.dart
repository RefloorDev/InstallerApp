import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reflore/common/button/my_button.dart';
import 'package:reflore/common/load_container/load_container.dart';
import 'package:reflore/common/label/item_label_text.dart';
import 'package:reflore/common/utilites/reflore_colors.dart';
import 'package:reflore/common/utilites/strings.dart';
import 'package:reflore/model/appointment_data.dart';
import 'package:reflore/pages/installer/bloc/installer_bloc.dart';
import 'package:reflore/repositories/dashboard/dashboard_api.dart';
import 'package:reflore/repositories/end_point/end_point.dart';
import 'package:reflore/common/utilites/logger.dart';
import 'package:intl/intl.dart';

Future paymentOptionCheckDialog(
  BuildContext context, {
  required String paymentMethod,
  required AppointmentData data,
  required InstallerDetailsBloc bloc,
  required Function(bool isVerify) onClick,
}) {
  return showGeneralDialog(
    context: context,
    barrierColor: RefloreColors.app_bg,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, __, ___) {
      return _CheckScreen(
        paymentMethod: paymentMethod,
        data: data,
        bloc: bloc,
        onClick: onClick,
      );
    },
  );
}

class _CheckScreen extends StatefulWidget {
  final String paymentMethod;
  final AppointmentData data;
  final InstallerDetailsBloc bloc;
  final Function(bool isVerify) onClick;

  const _CheckScreen({
    required this.paymentMethod,
    required this.data,
    required this.bloc,
    required this.onClick,
  });

  @override
  State<_CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<_CheckScreen> {
  final TextEditingController checkNumberController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    checkNumberController.dispose();
    super.dispose();
  }

  /// Reusable alert dialog matching the app style
  Future<void> _showAlertDialog(String message) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(20),
        backgroundColor: RefloreColors.login_border_color,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ItemLabelText(
              text: message,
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
                width: MediaQuery.of(ctx).size.width * 0.25,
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
  }

  Future<void> _onCollectTapped() async {
    if (_isProcessing) return;

    // ── 1. Validate check number FIRST ────────────────────────────────────
    final checkNumber = checkNumberController.text.trim();
    if (checkNumber.isEmpty) {
      await _showAlertDialog('Please enter check number');
      return;
    }

    // ── 2. Validate amount ────────────────────────────────────────────────
    final rawAmount = widget.data.balanceDue ?? widget.data.laborBillAmount;
    final double? amount =
        rawAmount != null ? double.tryParse(rawAmount.toString()) : null;

    if (amount == null || amount <= 0) {
      await _showAlertDialog(
          'Payment amount is not available.\nPlease contact support.');
      return;
    }

    setState(() => _isProcessing = true);
    widget.bloc.addIsLoading.add(true);

    bool isSuccess = false;

    try {
      final requestBody = {
        'Id': '',
        'SaleId': widget.data.saleId ?? '',
        'Amount': amount,
        'AuthorizationCode': checkNumber,
        'TypeDetail': 'Check',
        'Type': 'Deposit',
        'Received': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'SalesAppProcessor': true,
        'Status': 'Pending - GM',
      };

      printLog('createReceiptAdjustment REQUEST', requestBody);

      final response = await DashboardService().createReceiptAdjustment(
        EndPoints.refloor_auth,
        requestBody,
        {},
      );

      printLog('createReceiptAdjustment SUCCESS', response);

      isSuccess = true;
    } catch (e, stackTrace) {
      printLog('createReceiptAdjustment ERROR', e.toString());
      printLog('createReceiptAdjustment STACKTRACE', stackTrace.toString());
    } finally {
      setState(() => _isProcessing = false);
      widget.bloc.addIsLoading.add(false);
    }

    if (!mounted) return;

    if (isSuccess) {
      await _showAlertDialog('Payment Processed Successfully');
      widget.onClick(true);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RefloreColors.app_bg,
      appBar: AppBar(
        backgroundColor: RefloreColors.toolbarColor,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: ItemLabelText(
          text: widget.paymentMethod,
          fontSize: 18.0,
          fontWight: FontWeight.w600,
          isFont: true,
          fontColor: Colors.white,
        ),
      ),
      body: LoaderContainer(
        stream: widget.bloc.isLoading,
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
                    Text(
                      'Check Memo',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 16.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'By selecting "Turn-In Check" you are committing to collecting the physical check from the customer, and bringing the check back to your office so that the Manager can process the check at a future time.',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Check Number',
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 60,
                      child: TextField(
                        controller: checkNumberController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: RefloreColors.login_fields_color,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 18),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: RefloreColors.login_border_color,
                                width: 1.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: RefloreColors.login_border_color,
                                width: 1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: RefloreColors.login_border_color,
                                width: 1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          hintText: '00000',
                          hintStyle: GoogleFonts.inter(
                            color: Colors.grey,
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    GestureDetector(
                      onTap: _onCollectTapped,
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
  }
}
