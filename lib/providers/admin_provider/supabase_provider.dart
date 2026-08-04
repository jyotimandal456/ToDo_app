import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:untitled/AdminScreens/Admin_DashboardScreen.dart';
import 'package:untitled/AdminScreens/Admin_Mainscreen.dart';
import 'package:untitled/Auth/LoginScreen.dart';
import 'package:untitled/screens/mainscreen.dart';

class SupabaseProvider extends ChangeNotifier {
  final SupabaseClient supabase = Supabase.instance.client;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  bool isLoading = false;
  Map<String, dynamic> _userData = {};

  Map<String, dynamic> get userData => _userData;

  String _role = "";
  String get role => _role;

  Uint8List? _img;
  Uint8List? get img => _img;

  String? _image;
  String? get image => _image;

  User? get currentUser => supabase.auth.currentUser;

  bool get isLoggedIn => currentUser != null;

  Future<int?>getUserRole()async{
    final user = supabase.auth.currentUser;
    if(user==null) return null;
    final data=await supabase.from('users').select('role_id').eq('id',user.id).single();
    return data['role_id']as int?;
  }
  Future<void> login(BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();

      final result = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (result.user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login failed")),
        );
        return;
      }

      final int? role = await getUserRole();

      debugPrint("Role ID: $role");

      if (!context.mounted) return;

      if (role == 1) {
        debugPrint("Admin Login");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AdminMainscreen(),
          ),
        );
      } else {
        debugPrint("User Login");

        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (_) => Mainscreen(),
          ),
        );
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      debugPrint(e.toString());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Something went wrong")),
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
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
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
            builder: (_) => LoginScreen(),
          ),
        );
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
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
        MaterialPageRoute(
          builder: (_) => LoginScreen(),
        ),
            (route) => false,
      );

      ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(
          content: Text("Logged Out Successfully"),
        ),
      );
    } on AuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      debugPrint(e.toString());
    }
  }
  Future<void> checkUserSession(BuildContext context) async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        if (!context.mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LoginScreen(),
          ),
        );
        return;
      }

      final int? role = await getUserRole();

      debugPrint("Session Role: $role");

      if (!context.mounted) return;

      if (role == 1) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AdminMainscreen(),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => Mainscreen(),
          ),
        );
      }
    } catch (e) {
      debugPrint("Session Error: $e");
    }
  }  Future<void> getUserData() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final data = await supabase
          .from("users")
          .select()
          .eq("id", user.id)
          .single();

      _userData = data;

      _image = data["profile"];

      notifyListeners();
    } catch (e) {
      debugPrint("Get User Error: $e");
    }
  }
  Future<Uint8List?> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();

    final XFile? file = await picker.pickImage(source: source);

    if (file == null) return null;

    return await file.readAsBytes();
  }

  Future<void> selectImage() async {
    final Uint8List? pickedImage = await pickImage(ImageSource.gallery);

    if (pickedImage == null) return;

    _img = pickedImage;

    notifyListeners();

    await uploadImageToSupabase(pickedImage);
  }
  Future<void> uploadImageToSupabase(Uint8List imageBytes) async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final fileName = "${user.id}.png";

      await supabase.storage
          .from("profile_pic")
          .uploadBinary(
        "images/$fileName",
        imageBytes,
        fileOptions: const FileOptions(
          upsert: true,
          contentType: "image/png",
        ),
      );

      final imageUrl = supabase.storage
          .from("profile_pic")
          .getPublicUrl("images/$fileName");

      await supabase.from("users").update({
        "profile": imageUrl,
      }).eq("id", user.id);

      _image = imageUrl;

      debugPrint("Image Uploaded Successfully");
      debugPrint(imageUrl);

      notifyListeners();
    } catch (e) {
      debugPrint("Image Upload Error : $e");
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }
}