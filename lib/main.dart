import 'package:flutter/material.dart';
import 'screens/auth/login.dart';
import 'screens/user/user_home.dart';
//import 'screens/admin/admin_home.dart';

void main() {
  runApp(CinemaDarKRApp());
}

class CinemaDarKRApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cinema Dar KR',
      theme: ThemeData(primarySwatch: Colors.red),
      home: LoginPage(),
    );
  }
}
