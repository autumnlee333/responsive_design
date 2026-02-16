import 'package:flutter/material.dart';
import 'package:responsive_design/profile_card.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';


void main() async{

   // intialize firebase service *before* we display widgets
   // make sure flutter is ready before we call login service
  WidgetsFlutterBinding.ensureInitialized();

 
  
  // This is the verification step
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsive Design',

      home: const ProfileCard(),
    );
  }
}

