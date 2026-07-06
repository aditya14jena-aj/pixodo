import 'package:flutter/material.dart';
import 'package:todoapp/pages/home_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async{

  //initiate the hive
  await Hive.initFlutter();
  //open a box
  var box = await Hive.openBox('mybox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
      theme: ThemeData(
      useMaterial3: false, // Disables M3
      primarySwatch: Colors.yellow,
      textTheme: GoogleFonts.pixelifySansTextTheme(
          Theme.of(context).textTheme.apply(
            fontSizeFactor: 1.5,
            fontSizeDelta: 2.0
          ),
      )
    )
    );
  }
}