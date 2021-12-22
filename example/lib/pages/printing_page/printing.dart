import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubits.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

List<DropdownMenuItem<String>> get dropdownItems {
  const receiptData = '''
\u001B|cA\u001B|4C
ECP DEMO\n
\u001B|1C\u001B|lA
==============================================
     Description              P.pc/kg   Amount
==============================================
     BAMIGROETEN                          1,45
  3X DRINK LIMOEN                1,39     4,17
     KIP SATE SALADE                      2,89
                         =====================
\u001B|2CTOTAL             €8,51
\u001B|1C
                                  CASH   €8,51\n
4 Articles\n
15/11/2021 22:35 POS 1
Order Nr. 12345
\u001B|cA
\u001B|bC
Thank you for visiting us!
\u001B|!bC
\n
\u001B|75P
''';

  List<DropdownMenuItem<String>> menuItems = [
    const DropdownMenuItem(
      child: Text("This is printing example 1"),
      value: "This is printing example 1",
    ),
    const DropdownMenuItem(
      child: Text("Receipt Example"),
      value: receiptData,
    ),
    const DropdownMenuItem(
      child: Text("Flutter Info"),
      value: "Flutter is a cross-platform UI toolkit that is designed"
          " to allow code reuse across operating systems such as iOS and "
          "Android, while also allowing applications to interface "
          "directly with underlying platform services.",
    ),
  ];
  return menuItems;
}

class PrintingPage extends StatefulWidget {
  const PrintingPage({Key? key}) : super(key: key);

  @override
  State<PrintingPage> createState() => _PrintingPageState();
}

class _PrintingPageState extends State<PrintingPage> {
  String selectedValue = "This is printing example 1";
  String fieldValue = "Nothing Entered";
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var printerCubit = BlocProvider.of<PrinterCubit>(context);
    printerCubit.openPeripheral();
    return GestureDetector(
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);

        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: UiuxColours.appBarColour,
          centerTitle: true,
          title: const Text(
            "Printing Page",
          ),
        ),
        body: SafeArea(
          child: BlocConsumer<PrinterCubit, PeripheralState>(
            listener: (context, state) {
              if (state is PrintNormalComplete) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    duration: Duration(seconds: 5),
                    behavior: SnackBarBehavior.floating,
                    content: Text(
                      'Print Complete',
                    ),
                  ),
                );
              }
            },
            listenWhen: (previousState, nextState) {
              return nextState is PrintNormalComplete;
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GeneralButton(
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 80.0,
                        child: const Text(
                          'Claim',
                          style: TextStyle(
                            fontSize: 12.0,
                          ),
                        ),
                        buttonDisabled: printerCubit.state is! PeripheralOpened,
                        onPressed: () {
                          setState(() {
                            printerCubit.claimPeripheral();
                          });
                        },
                      ),
                      const SizedBox(width: 5.0),
                      GeneralButton(
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 80.0,
                        child: const Text(
                          'Enable',
                          style: TextStyle(
                            fontSize: 12.0,
                          ),
                        ),
                        buttonDisabled:
                            printerCubit.state is! PeripheralClaimed,
                        onPressed: () {
                          setState(() {
                            printerCubit.enablePeripheral();
                          });
                        },
                      ),
                      const SizedBox(width: 5.0),
                      GeneralButton(
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 80.0,
                        child: const Text(
                          'Disable',
                          style: TextStyle(
                            fontSize: 12.0,
                          ),
                        ),
                        buttonDisabled:
                            printerCubit.state is! PeripheralEnabled,
                        onPressed: () {
                          setState(() {
                            printerCubit.disablePeripheral();
                          });
                        },
                      ),
                      const SizedBox(width: 5.0),
                      GeneralButton(
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 80.0,
                        child: const Text(
                          'Release',
                          style: TextStyle(
                            fontSize: 12.0,
                          ),
                        ),
                        buttonDisabled:
                            printerCubit.state is! PeripheralClaimed,
                        onPressed: () {
                          setState(() {
                            printerCubit.releasePeripheral();
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20.0),
                  Card(
                    color: Colors.grey.shade100,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Scrollbar(
                            isAlwaysShown: true,
                            controller: _scrollController,
                            thickness: 8.0,
                            child: TextField(
                              scrollController: _scrollController,
                              enableInteractiveSelection: true,
                              onChanged: (text) {
                                fieldValue = text;
                              },
                              maxLines: 3,
                              minLines: 3,
                              keyboardType: TextInputType.multiline,
                              decoration: const InputDecoration(
                                fillColor: Colors.white,
                                filled: true,
                                contentPadding: EdgeInsets.all(10),
                                border: OutlineInputBorder(),
                                hintText: "Enter your text here",
                              ),
                            ),
                          ),
                        ),
                        GeneralButton(
                          onPressed: () {
                            printerCubit.printNormal(fieldValue);
                          },
                          buttonDisabled:
                              printerCubit.state is! PeripheralEnabled,
                          style: ECPButtonStyles.primaryButtonStyle,
                          buttonHeight: 40.0,
                          buttonWidth: 100.0,
                          child: const Text('Print'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        DropdownButton(
                            value: selectedValue,
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedValue = newValue!;
                              });
                            },
                            items: dropdownItems),
                        GeneralButton(
                          onPressed: () {
                            printerCubit.printNormal(selectedValue);
                          },
                          buttonDisabled:
                              printerCubit.state is! PeripheralEnabled,
                          style: ECPButtonStyles.primaryButtonStyle,
                          buttonHeight: 40.0,
                          buttonWidth: 100.0,
                          child: const Text('Print'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50.0),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        GeneralButton(
                          onPressed: () async {
                            printerCubit.dispose();
                            Navigator.pushNamedAndRemoveUntil(
                                context,
                                AppRouting.home,
                                (Route<dynamic> route) => false);
                          },
                          style: ECPButtonStyles.primaryButtonStyle,
                          buttonHeight: 40.0,
                          buttonWidth: 200.0,
                          child: const Text('Home'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
