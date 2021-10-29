import 'package:flutter/material.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class ScanningPage extends StatefulWidget {
  const ScanningPage({Key? key}) : super(key: key);

  @override
  State<ScanningPage> createState() => _ScanningPageState();
}

class _ScanningPageState extends State<ScanningPage> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: UiuxColours.appBarColour,
          centerTitle: true,
          title: const Text(
            "Scanning Page",
          ),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  SizedBox(
                    height: 10,
                  )
                ],
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GeneralButton(
                      onPressed: () {
                        Navigator.popAndPushNamed(
                          context,
                          AppRouting.home,
                        );
                      },
                      style: ECPButtonStyles.primaryButtonStyle,
                      buttonHeight: 40.0,
                      buttonWidth: 200.0,
                      child: const Text('Home'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
