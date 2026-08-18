import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reflore/app/arch/bloc_provider.dart';
import 'package:reflore/common/dialog/buttons_dialog.dart';
import 'package:reflore/common/label/item_label_text.dart';
import 'package:reflore/common/load_container/load_container.dart';
import 'package:reflore/common/utilites/reflore_colors.dart';
import 'package:reflore/di/app_injector.dart';
import 'package:reflore/di/i_login_page.dart';
import 'package:reflore/model/appointment_data.dart';
import 'package:reflore/model/installer_ready_to_pay_data.dart';
import 'package:reflore/pages/dashboard/bloc/dashboard_bloc.dart';
import 'package:reflore/pages/dashboard/widget/item_installation.dart';
import 'package:reflore/pages/dashboard/widget/item_payment_eligibility.dart';

import '../../common/dialog/common_dialog.dart';
import '../../common/utilites/strings.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  DashboardPageState createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  DashboardBloc? bloc;

  @override
  void initState() {
    bloc = BlocProvider.of(context);
    validateErrorMsg();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RefloreColors.app_bg,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: RefloreColors.toolbarColor,
        title: ItemLabelText(
            text: Strings.installerList,
            fontSize: 18.0,
            fontWight: FontWeight.w600,
            isFont: true,
            fontColor: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24.0),
            child: GestureDetector(
              onTap: () {
                buttonsDialog(
                  context,
                  "Are you sure you want to logout?",
                  Strings.yes,
                  Strings.cancel,
                  (type) async {
                    if (type == 0) {
                      await bloc!.userDataStore!.deleteUser();
                      Get.offAll(AppInjector.instance.login());
                    }
                  },
                );
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: RefloreColors.button_color,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout,
                  color: Colors.white,
                  size: 20.0,
                ),
              ),
            ),
          ),
        ],
      ),
      body: LoaderContainer(
        stream: bloc!.isLoading,
        child: RefreshIndicator(
          onRefresh: () => _refreshData(context),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: StreamBuilder<int>(
                initialData: 0,
                stream: bloc!.tabSelect,
                builder: (context, st) {
                  return Column(
                    children: [
                      Container(
                        color: RefloreColors.toolbarColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                                flex: 5,
                                child: GestureDetector(
                                  onTap: () {
                                    bloc!.addTabSelect.add(0);
                                    _refreshData(context);
                                  },
                                  child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12, horizontal: 4),
                                      decoration: BoxDecoration(
                                          color: (st.data == 0)
                                              ? RefloreColors.button_color
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                              color: (st.data == 0)
                                                  ? RefloreColors
                                                      .login_border_color
                                                  : Colors.transparent,
                                              width: 1.5)),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: ItemLabelText(
                                          text: Strings.installation,
                                          fontSize: 12.0,
                                          fontColor: Colors.white,
                                          fontWight: FontWeight.w600,
                                          isFont: true,
                                          maxlines: 1,
                                        ),
                                      )),
                                )),
                            Expanded(
                                flex: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    bloc!.addTabSelect.add(1);
                                    _refreshData(context);
                                  },
                                  child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12, horizontal: 4),
                                      decoration: BoxDecoration(
                                          color: (st.data == 1)
                                              ? RefloreColors.button_color
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                              color: (st.data == 1)
                                                  ? RefloreColors
                                                      .login_border_color
                                                  : Colors.transparent,
                                              width: 1.5)),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: ItemLabelText(
                                          text: Strings.services,
                                          fontSize: 12.0,
                                          fontColor: Colors.white,
                                          fontWight: FontWeight.w600,
                                          isFont: true,
                                          maxlines: 1,
                                        ),
                                      )),
                                )),
                            StreamBuilder<bool>(
                              initialData: false,
                              stream: bloc!.isParentStaffStream,
                              builder: (context, isParent) {
                                if (isParent.data == true)
                                  return const SizedBox.shrink();
                                return Expanded(
                                  flex: 7,
                                  child: GestureDetector(
                                    onTap: () {
                                      bloc!.addTabSelect.add(2);
                                      _refreshData(context);
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12, horizontal: 4),
                                      decoration: BoxDecoration(
                                        color: (st.data == 2)
                                            ? RefloreColors.button_color
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: (st.data == 2)
                                                ? RefloreColors
                                                    .login_border_color
                                                : Colors.transparent,
                                            width: 1.5),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: ItemLabelText(
                                            text: Strings.paymentEligibility,
                                            fontSize: 12.0,
                                            fontColor: Colors.white,
                                            fontWight: FontWeight.w600,
                                            isFont: true,
                                            maxlines: 1),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      if (st.data == 2)
                        StreamBuilder<List<InstallerReadyToPayData>>(
                          initialData: const [],
                          stream: bloc!.readyToPayData,
                          builder: (b, s) {
                            return (s.hasData && s.data!.isNotEmpty)
                                ? ListView.builder(
                                    itemCount: s.data!.length,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemBuilder: (b, i) =>
                                        itemPaymentEligibility(
                                            context, bloc, s.data![i]))
                                : SizedBox(
                                    height: MediaQuery.of(context).size.height *
                                        0.75,
                                    width: double.infinity,
                                    child: Center(
                                      child: ItemLabelText(
                                        text:
                                            'There are currently no pending payments',
                                        fontColor: Colors.white,
                                        fontSize: 18.0,
                                        isFont: true,
                                      ),
                                    ),
                                  );
                          },
                        )
                      else
                        StreamBuilder<List<AppointmentData>>(
                            initialData: const [],
                            stream: bloc!.dashboardData,
                            builder: (b, s) {
                              return (s.hasData && s.data!.isNotEmpty)
                                  ? ListView.builder(
                                      itemCount: s.data!.length,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemBuilder: (b, i) {
                                        if (st.data == 0) {
                                          return (s.data![i].activityType !=
                                                  "Service")
                                              ? itemInstallation(context,
                                                  st.data!, bloc, s.data![i])
                                              : const SizedBox();
                                        } else if (st.data == 1) {
                                          return (s.data![i].activityType ==
                                                  "Service")
                                              ? itemInstallation(context,
                                                  st.data!, bloc, s.data![i])
                                              : const SizedBox();
                                        }
                                        return const SizedBox();
                                      })
                                  : SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.75,
                                      width: double.infinity,
                                      child: Center(
                                        child: ItemLabelText(
                                          text: 'No Appointments',
                                          fontColor: Colors.white,
                                          fontSize: 18.0,
                                          isFont: true,
                                        ),
                                      ),
                                    );
                            }),
                    ],
                  );
                }),
          ),
        ),
      ),
    );
  }

  Future<void> _refreshData(BuildContext context) async {
    return bloc!.setListeners();
  }

  void validateErrorMsg() {
    bloc!.errMsg.listen((event) {
      if (event.isNotEmpty) {
        commonDialog(context, event, Strings.ok, () {});
      }
    });
  }
}