import 'package:flutter/material.dart';
import 'package:get/get.dart';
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

Future collectPaymentDialog(BuildContext context, AppointmentData data, InstallerDetailsBloc bloc, Function(bool isVerify) onClick) {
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
            onPressed: () {
              Navigator.of(context).pop();
            },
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
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: RefloreColors.toolbarColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPaymentOption(
                      context,
                      index: 1,
                      label: 'Cash',
                      data: data,
                      bloc: bloc,
                      onClick: onClick,
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      context,
                      index: 2,
                      label: 'Credit Card',
                      data: data,
                      bloc: bloc,
                      onClick: onClick,
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      context,
                      index: 3,
                      label: 'Debit Card',
                      data: data,
                      bloc: bloc,
                      onClick: onClick,
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      context,
                      index: 4,
                      label: 'E-Check',
                      data: data,
                      bloc: bloc,
                      onClick: onClick,
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      context,
                      index: 5,
                      label: 'Check',
                      data: data,
                      bloc: bloc,
                      onClick: onClick,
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
    onTap: () async {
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
      } else if (label == 'E-Check') {
        paymentOptionECheckDialog(
          context,
          paymentMethod: label,
          data: data,
          bloc: bloc,
          onClick: onClick,
        );
      } else if (label == 'Check') {
        paymentOptionCheckDialog(
          context,
          paymentMethod: label,
          data: data,
          bloc: bloc,
          onClick: onClick,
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
