import 'package:flutter/material.dart';
import 'package:ui_peripheral_agent_example/pages/home_page/home_page_view.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Scaffold(
        body: HomePageView(),
      ),
    );
  }
}
