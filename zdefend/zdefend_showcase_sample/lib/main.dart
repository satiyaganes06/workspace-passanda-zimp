import 'dart:developer';

import 'package:flutter/material.dart';

import 'package:zdefend_flutter/zdefend.dart';
import 'package:zdefend_showcase_sample/linked_functions_view.dart';
import 'package:zdefend_showcase_sample/threats_view.dart';
import 'package:zdefend_showcase_sample/zdefend_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    ZDefend.shutdown();
    super.dispose();
  }


  void onDeviceStatusChange(ZDeviceStatus status) {
    log(status.toString());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('zDefend Showcase Sample'),
        ),
        body: IndexedStack(index: _selectedIndex, children: const <Widget>[ZDefendView(), ThreatsView(), LinkedFunctionsView()]),
        bottomNavigationBar: createBottomNavBar(context),
      ),
    );
  }

  BottomNavigationBar createBottomNavBar(BuildContext buildContext) {
    return BottomNavigationBar(
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(icon: Icon(Icons.shield_outlined), label: 'ZDefend'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Threats"),
        BottomNavigationBarItem(icon: Icon(Icons.functions), label: "Linked Fuctions")
      ],
      currentIndex: _selectedIndex,
      onTap: (int index) {
        setState(() => _selectedIndex = index);
      },
    );
  }
}
