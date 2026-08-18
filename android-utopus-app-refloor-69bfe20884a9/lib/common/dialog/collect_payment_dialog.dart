import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:reflore/common/button/my_button.dart';
import 'package:reflore/common/dialog/payment_option_credit_card.dart';
import 'package:reflore/common/dialog/payment_option_debit_card.dart';
import 'package:reflore/common/dialog/payment_option_e_check.dart';
import 'package:reflore/common/dialog/payment_option_check.dart';
import 'package:reflore/common/dialog/payment_option_cash.dart';
import 'package:reflore/common/label/item_label_text.dart';
import 'package:reflore/common/utilites/reflore_colors.dart';
import 'package:reflore/common/utilites/strings.dart';
import 'package:reflore/model/appointment_data.dart';
import 'package:reflore/pages/installer/bloc/installer_bloc.dart';

Future collectPaymentDialog(
  BuildContext context,
  AppointmentData data,
  InstallerDetailsBloc bloc,
  Function(bool isVerify) onClick,
) {
  String _formatBalance(dynamic rawAmount) {
    if (rawAmount == null) return '\$0.00';
    final cleanStr = rawAmount.toString().replaceAll('\$', '').replaceAll(',', '').trim();
    final double? parsed = double.tryParse(cleanStr);
    if (parsed != null) {
      final formatter = NumberFormat('#,##0.00', 'en_US');
      return '\$${formatter.format(parsed)}';
    }
    final s = rawAmount.toString();
    return s.contains('\$') ? s : '\$$s';
  }

  // ValueNotifier drives the Balance Due label reactively
  final balanceNotifier = ValueNotifier<String>(
    _formatBalance(data.balanceDue ?? data.laborBillAmount),
  );

  // Wrapped onClick: reset balance to $0.00 on success, then forward
  void wrappedOnClick(bool isVerify) {
    if (isVerify) {
      balanceNotifier.value = '\$0.00';
      // ✅ FIX: persist the cleared balance back onto the model so that
      // re-opening this dialog (after going back and returning) still
      // shows $0.00 instead of the original amount.
      data.balanceDue = '0.00';
    }
    onClick(isVerify);
  }

  return showGeneralDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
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
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: ItemLabelText(
            text: Strings.collectPayment,
            fontSize: 18.0,
            fontWight: FontWeight.w600,
            isFont: true,
            fontColor: Colors.white,
          ),
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          color: RefloreColors.app_bg,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16.0, vertical: 20.0),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: RefloreColors.toolbarColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12.0, vertical: 20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Balance Due — updates to $0.00 after any successful payment
                    Padding(
                      padding:
                          const EdgeInsets.only(left: 15.0, bottom: 20.0),
                      child: ValueListenableBuilder<String>(
                        valueListenable: balanceNotifier,
                        builder: (_, balance, __) => ItemLabelText(
                          text: 'Balance Due : $balance',
                          fontColor: Colors.white,
                          fontSize: 16.0,
                          fontWight: FontWeight.w600,
                          isFont: true,
                        ),
                      ),
                    ),
                    _buildPaymentOption(
                      context,
                      index: 1,
                      label: 'Cash',
                      data: data,
                      bloc: bloc,
                      onClick: wrappedOnClick, // ✅ wrapped
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      context,
                      index: 2,
                      label: 'Credit Card',
                      data: data,
                      bloc: bloc,
                      onClick: wrappedOnClick, // ✅ wrapped
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      context,
                      index: 3,
                      label: 'Debit Card',
                      data: data,
                      bloc: bloc,
                      onClick: wrappedOnClick, // ✅ wrapped
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      context,
                      index: 4,
                      label: 'E-Check / ACH',
                      data: data,
                      bloc: bloc,
                      onClick: wrappedOnClick, // ✅ wrapped
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      context,
                      index: 5,
                      label: 'Turn-In Check',
                      data: data,
                      bloc: bloc,
                      onClick: wrappedOnClick, // ✅ wrapped
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildPaymentOption(
  BuildContext context, {
  required int index,
  required String label,
  required AppointmentData data,
  required InstallerDetailsBloc bloc,
  required Function(bool isVerify) onClick,
}) {
  return GestureDetector(
    onTap: () {
      if (label == 'Credit Card') {
        paymentOptionCardDialog(
          context,
          paymentMethod: label,
          data: data,
          bloc: bloc,
          onClick: onClick,
        );
      } else if (label == 'Debit Card') {
        paymentOptionDebitCardDialog(
          context,
          paymentMethod: label,
          data: data,
          bloc: bloc,
          onClick: onClick,
        );
      } else if (label == 'E-Check / ACH') {
        paymentOptionECheckDialog(
          context,
          paymentMethod: label,
          data: data,
          bloc: bloc,
          onClick: onClick,
        );
      } else if (label == 'Turn-In Check') {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              decoration: BoxDecoration(
                color: RefloreColors.toolbarColor,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ItemLabelText(
                    text: 'Turn-In Check',
                    fontColor: Colors.white,
                    fontSize: 16.0,
                    fontWight: FontWeight.w700,
                    isFont: true,
                    textAlignment: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ItemLabelText(
                    text: 'Are you sure that you want to collect the physical check and bring it back to the office for later processing?',
                    fontColor: Colors.white,
                    fontSize: 14.0,
                    fontWight: FontWeight.w400,
                    isFont: true,
                    textAlignment: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: myButton(
                            width: double.infinity,
                            height: 46,
                            isChange: 0,
                            child: Center(
                              child: ItemLabelText(
                                text: Strings.cancel,
                                fontColor: Colors.white,
                                fontSize: 14.0,
                                fontWight: FontWeight.w600,
                                isFont: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(ctx);
                            paymentOptionCheckDialog(
                              context,
                              paymentMethod: label,
                              data: data,
                              bloc: bloc,
                              onClick: onClick,
                            );
                          },
                          child: myButton(
                            width: double.infinity,
                            height: 46,
                            isChange: 0,
                            child: Center(
                              child: ItemLabelText(
                                text: Strings.continueText,
                                fontColor: Colors.white,
                                fontSize: 14.0,
                                fontWight: FontWeight.w600,
                                isFont: true,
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
      } else {
        paymentOptionDetailsDialog(
          context,
          paymentMethod: label,
          data: data,
          bloc: bloc,
          onClick: onClick,
        );
      }
    },
    child: myButton(
      width: Get.width,
      height: 57,
      isChange: 0,
      child: Padding(
        padding: const EdgeInsets.only(left: 15.0, right: 15.0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: ItemLabelText(
            text: '$index. $label',
            fontColor: Colors.white,
            fontWight: FontWeight.w600,
            isFont: true,
            fontSize: 16.0,
          ),
        ),
      ),
    ),
  );
}