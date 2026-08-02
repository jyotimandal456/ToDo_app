import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:untitled/Auth/LoginScreen.dart';
import 'package:untitled/screens/mainscreen.dart';

import '../../AdminScreens/Admin_DashboardScreen.dart';

class SupabaseProvider extends ChangeNotifier {
  final SupabaseClient supabase = Supabase.instance.client;

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  bool isLoading = false;
  String _role = '';
  String get role => _role;

  Future<void> login(BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();


      final result = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final user = result.user;

      if (user == null) {
        return;
      }

      debugPrint("UID : ${user.id}");
      debugPrint("Email : ${user.email}");

      /// Get user record
      final userData = await supabase
          .from("users")
          .select()
          .eq("id", user.id)
          .single();

      debugPrint("User Data : $userData");

      final int roleId = userData["role_id"];

      /// Get role name
      final roleData = await supabase
          .from("roles")
          .select()
          .eq("id", roleId)
          .single();

      debugPrint("Role Data : $roleData");
      print("Role ID: $roleId");
      _role = roleData["roles_name"];

      debugPrint("Role Name : $_role");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Login Successful"),
          backgroundColor: Colors.green,
        ),
      );

      emailController.clear();
      passwordController.clear();

      if (_role.toLowerCase() == "admin") {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AdminDashboardscreen(),
          ),
        );
      } else {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>  Mainscreen(),
          ),
        );
      }
    } on AuthException catch (e) {
      debugPrint("Auth Error : ${e.message}");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      debugPrint("Login Error : $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong"),
        ),
      );
    } finally {
      isLoading = false;
      notifyListeners();

    }
  }

  Future<void> register(BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();

      final result = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (result.user != null) {
        await supabase.from("users").insert({
          "id": result.user!.id,
          "name": nameController.text.trim(),
          "email": emailController.text.trim(),
          "role_id": 2,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Account Created Successfully"),
            backgroundColor: Colors.green,
          ),
        );

        nameController.clear();
        emailController.clear();
        passwordController.clear();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>  LoginScreen(),
          ),
        );
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
  Future<void> logout(BuildContext context) async {
    try {
      await supabase.auth.signOut();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
        (route) => false,
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Logged Out Successfully")));
    } on AuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  User? get currentUser => supabase.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
