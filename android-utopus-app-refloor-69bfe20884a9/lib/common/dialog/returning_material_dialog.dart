import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reflore/common/button/my_button.dart';
import 'package:reflore/common/dialog/common_dialog.dart';
import 'package:reflore/common/label/item_label_text.dart';
import 'package:reflore/common/load_container/load_container.dart';
import 'package:reflore/common/utilites/reflore_colors.dart';
import 'package:reflore/common/utilites/strings.dart';
import 'package:reflore/model/appointment_data.dart';
import 'package:reflore/pages/installer/bloc/installer_bloc.dart';

Future returningMaterialDialog(
  BuildContext context,
  AppointmentData data,
  InstallerDetailsBloc bloc,
  Function(bool isVerify) onClick,
) {
  final TextEditingController materialController = TextEditingController();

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
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: ItemLabelText(
            text: Strings.returningMaterial,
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
                decoration: BoxDecoration(
                  color: RefloreColors.toolbarColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 25.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ItemLabelText(
                        text: Strings.returningMaterial,
                        fontSize: 18.0,
                        fontWight: FontWeight.w600,
                        isFont: true,
                        fontColor: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      ItemLabelText(
                        text: 'Enter details of materials being returned',
                        fontColor: Colors.white70,
                        fontSize: 14.0,
                        fontWight: FontWeight.w400,
                        isFont: true,
                      ),
                      const SizedBox(height: 20),
                      ItemLabelText(
                        text: 'Materials To Return',
                        fontColor: Colors.white70,
                        fontSize: 14.0,
                        fontWight: FontWeight.w500,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: RefloreColors.login_fields_color,
                          border: Border.all(color: RefloreColors.login_border_color, width: 1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: TextField(
                          controller: materialController,
                          maxLines: 5,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.all(16),
                            border: InputBorder.none,
                            hintText: 'Describe the materials being returned...',
                            hintStyle: GoogleFonts.inter(
                              color: Colors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      GestureDetector(
                        onTap: () {
                          if (materialController.text.trim().isEmpty) {
                            commonDialog(context, 'Please enter the materials to return.', Strings.ok, () {});
                            return;
                          }
                          bloc.returningMaterial(context, materialController.text.trim(), () {
                            onClick(true);
                            Navigator.of(context).pop();
                            Get.snackbar(
                              'Success',
                              'Returning material submitted successfully.',
                              colorText: Colors.white,
                              backgroundColor: Colors.green,
                              icon: const Icon(Icons.check_circle, color: Colors.white),
                            );
                          });
                        },
                        child: myButton(
                          width: Get.width,
                          height: 57,
                          isChange: 0,
                          child: Center(
                            child: ItemLabelText(
                              text: Strings.submit,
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
