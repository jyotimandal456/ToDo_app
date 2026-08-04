import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:untitled/AdminScreens/Admin_DashboardScreen.dart';
import 'package:untitled/providers/admin_provider/AdminTaskProvider.dart';
import 'package:untitled/providers/admin_provider/Admin_provider.dart';
import 'package:untitled/providers/admin_provider/supabase_provider.dart';
import 'package:untitled/providers/userProvider/home_provider.dart';
import 'package:untitled/screens/Dashbordscreen.dart';
import 'package:untitled/screens/Introscreen.dart';
import 'package:untitled/Auth/loginScreen.dart';
import 'package:untitled/screens/mainscreen.dart';
import 'package:untitled/screens/sliver.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['ANON_KEY']!,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_)=>SupabaseProvider()),
        ChangeNotifierProvider(create: (_)=>AdminTaskProvider()),

      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
          themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: Homescreen() ,
        );
      },
    );
  }
}
