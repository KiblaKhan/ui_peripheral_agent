import 'package:flutter/material.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

List<DropdownMenuItem<String>> get dropdownItems {
  List<DropdownMenuItem<String>> menuItems = [
    const DropdownMenuItem(
        child: Text("This is printing example 1"),
        value: "This is printing example 1"),
    const DropdownMenuItem(
        child: Text("Receipt Example"),
        value: "Receipt\r\nDiet Coke .... 1.00\r\nTotal: 1.00"),
    const DropdownMenuItem(
        child: Text("Flutter Info"),
        value: "Flutter is a cross-platform UI toolkit that is designed"
            " to allow code reuse across operating systems such as iOS and "
            "Android, while also allowing applications to interface "
            "directly with underlying platform services."),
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
    openPrinter();
  }

  void closePrinter() async {
    await UiPeripheralAgent.closePrinter;
  }

  void openPrinter() async {
    await UiPeripheralAgent.openPrinter;
  }

  void printText(String message) async {
    await UiPeripheralAgent.sendToPrinter(message);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);

        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          appBar: AppBar(
            backgroundColor: UiuxColours.appBarColour,
            centerTitle: true,
            title: const Text(
              "Printing Page",
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Row(
                //   children: const [Text('Status: Unavailable')],
                // ),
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
                          printText(selectedValue);
                        },
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 100.0,
                        child: const Text('Print'),
                      ),
                    ],
                  ),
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
                                hintText: "Enter your text here"),
                          ),
                        ),
                      ),
                      GeneralButton(
                        onPressed: () {
                          printText(fieldValue);
                        },
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 100.0,
                        child: const Text('Print'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50.0),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: GeneralButton(
                    onPressed: () {
                      closePrinter();
                      Navigator.pushNamedAndRemoveUntil(context,
                          AppRouting.home, (Route<dynamic> route) => false);
                    },
                    style: ECPButtonStyles.primaryButtonStyle,
                    buttonHeight: 40.0,
                    buttonWidth: 200.0,
                    child: const Text('Home'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
