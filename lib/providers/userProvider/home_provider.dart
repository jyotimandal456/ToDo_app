import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart' as stroage;
import 'package:image_picker/image_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:intl/intl.dart';
import 'package:omni_datetime_picker/omni_datetime_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:untitled/Auth/loginScreen.dart';
import 'package:untitled/screens/mainscreen.dart';

import '../../services/dio_introcepter.dart';

class HomeProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final supabase = Supabase.instance.client;
  List<dynamic> _data = [];
  List<dynamic> get data => _data;
  File? profileImage;
  // String? _userId;
  // String? get userId=>_userId;
  // String? _token;
  // String? get token=>_token;
  String? _accessToken;
  String? get acessToken => _accessToken;
  String? _refreshToken;
  String? get refreshToken => _refreshToken;
  Map<String, dynamic> _dataa = {};
  Map<String, dynamic> get dataa => _dataa;
  TextEditingController _controller = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  TextEditingController get controller => _controller;
  TextEditingController get usernameController => _usernameController;
  TextEditingController get passwordController => _passwordController;

  TextEditingController _datecontroller = TextEditingController();
  TextEditingController get datecontroller => _datecontroller;

  TextEditingController _descriptionController = TextEditingController();
  TextEditingController get descriptionController => _descriptionController;

  TextEditingController _timecontroller = TextEditingController();
  TextEditingController get timecontroller => _timecontroller;

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  String _selectedCategory = "work";
  String get selectedCategory => _selectedCategory;

  String? _startTime;
  String? _endTime;
  String? get startTime => _startTime;
  String? get endTime => _endTime;

  TextEditingController _startTimecontroller = TextEditingController();
  TextEditingController get startTimecontroller => _startTimecontroller;

  TextEditingController _endTimecontroller = TextEditingController();
  TextEditingController get endTimecontroller => _endTimecontroller;

  static final HomeProvider _instance = HomeProvider();
  static HomeProvider get instance => _instance;

  Future<bool> login(String username, String password) async {
    final response = await _authService.login(username, password);

    debugPrint("After calling auth service ");
    debugPrint(response.toString());

    if (response == null) {
      return false;
    }

    _accessToken = response["accessToken"];
    _refreshToken = response["refreshToken"];

    notifyListeners();

    return true;
  }

  Future<void> fetchProfile() async {
    _dataa = await _authService.fetchProfile();
    notifyListeners();
  }

  Future<void> loadSession() async {
    _accessToken = await _authService.getAccessToken();
    _refreshToken = await _authService.getRefreshToken();
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();

    _accessToken = null;
    _refreshToken = null;
    _dataa.clear();

    notifyListeners();
  }

  Future<bool> isLoggedIn() async {
    return await _authService.isLoggedIn();
  }

  void toast() {
    Fluttertoast.showToast(msg: 'Task created Successfully');
  }

  //  Uint8List? profileImage;
  //   Future<Uint8List?> pickImage(ImageSource source) async {
  //     final ImagePicker picker = ImagePicker();
  //     final XFile? file = await picker.pickImage(source: source);
  //     if (file != null) {
  //       return await file.readAsBytes();
  //     }
  //     return null;
  //   }
  //
  //   Future<void> selectImage() async {
  //     profileImage = await pickImage(ImageSource.gallery);
  //     notifyListeners();
  //   }

  Future<void> selectImage() async {
    final picker = ImagePicker();
    final picKedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picKedFile == null) return;
    profileImage = File(picKedFile.path);
    notifyListeners();
    await uploadImage();
  }

  Future<void> uploadImage() async {
    try {
      final user = supabase.auth.currentUser;

      print("Current User: ${user?.id}");

      if (user == null || profileImage == null) return;

      final filePath = "images/${user.id}${extension(profileImage!.path)}";

      print("User: ${supabase.auth.currentUser}");
      print("Session: ${supabase.auth.currentSession}");
      print("Path: $filePath");

      await supabase.storage.from("profile_pic").remove([filePath]);

      print("Old image deleted");

      await supabase.storage
          .from("profile_pic")
          .upload(filePath, profileImage!);

      print("Image uploaded");

      final imageUrl = supabase.storage
          .from("profile_pic")
          .getPublicUrl(filePath);

      await supabase
          .from("users")
          .update({"profile": imageUrl})
          .eq("id", user.id);

      print("Database updated");

      await getUserData();
    } catch (e) {
      print("ERROR: $e");
    }
  }

  Future<void> pickTime(BuildContext context) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      timecontroller.text = picked.format(context);
      notifyListeners();
    }
  }

  void pickStartTime(BuildContext context) async {
    DateTime? dateTime = await showOmniDateTimePicker(
      context: context,
      type: OmniDateTimePickerType.time,
      is24HourMode: false,
    );

    if (dateTime != null) {
      _startTime = DateFormat('hh:mm a').format(dateTime);
      _startTimecontroller.text = _startTime!;
    }
    notifyListeners();
  }

  void pickEndTime(BuildContext context) async {
    DateTime? picked = await showOmniDateTimePicker(
      context: context,
      type: OmniDateTimePickerType.time,
    );

    if (picked != null) {
      _endTime = DateFormat('hh:mm a').format(picked);
      _endTimecontroller.text = _endTime!;
    }
    notifyListeners();
  }

  //int currentIndex = 0;
  int selectedIndex = DateTime.now().weekday - 1;
  DateTime selectedDate = DateTime.now();

  List<Map<String, dynamic>> habits = [
    {
      "title": "Sleep",
      "description": "Sleep for 8 hours",
      "date": "14/06/2026",
      "time": "9:00",
    },
    {
      "title": "Drink Water",
      "description": "Drink 2 liters of water",
      "date": "14/06/2026",
      "time": "7:30",
    },
  ];
  List<dynamic> _foundTasks = [];

  List<dynamic> get foundTasks => _foundTasks;

  HomeProvider() {
    _foundTasks = List.from(data);
  }

  void runFilter(String enteredKeyword) {
    if (enteredKeyword.trim().isEmpty) {
      _foundTasks = List.from(_data);
    } else {
      _foundTasks = data.where((task) {
        return task['title'].toString().toLowerCase().contains(
          enteredKeyword.toLowerCase(),
        );
      }).toList();
    }

    notifyListeners();
  }

  //delete
  // void delete(Map<String, dynamic> task) {
  //   _data.remove(task);
  //   runFilter('');
  //   notifyListeners();
  // }

  //add habit
  void addHabit(
    String title,
    String description,
    String date,
    String start,
    String end,
  ) {
    _data.add({
      "title": title,
      "description": description,
      "date": date,
      "start": start,
      "end": end,
    });
    runFilter('');
    notifyListeners();
  }

  // void editHabit(int index,
  //     String title,
  //     String description,
  //     String date,
  //     String time,
  //     String category,
  //     ) {
  //   _data[index] = {
  //     "title": title,
  //     "description": description,
  //     "date": date,
  //     "time": time,
  //     "category":category,
  //   };
  //
  //   runFilter('');
  //   notifyListeners();
  // }

  void clearControllers() {
    controller.clear();
    descriptionController.clear();
    datecontroller.clear();
    startTimecontroller.clear();
    endTimecontroller.clear();
    usernameController.clear();
    passwordController.clear();
  }

  void changeDate(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  void updateSelectDate(DateTime date) {
    selectedDate = date;
    datecontroller.text = '${date.day}/${date.month}/${date.year}';
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  Future<void> getData() async {
    http.Response response = await http.get(
      Uri.parse('https://6a34f1e68248ee962fa5d77c.mockapi.io/api/jyoti/todo'),
    );
    _data = jsonDecode(response.body);
    _foundTasks = List<dynamic>.from(_data);
    notifyListeners();
    print(_foundTasks);
  }

  Future<void> postData(BuildContext context) async {
    http.Response response = await http.post(
      Uri.parse('https://6a34f1e68248ee962fa5d77c.mockapi.io/api/jyoti/todo'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        "title": controller.text.trim(),
        "description": descriptionController.text.trim(),
        "date": datecontroller.text.trim(),
        // "time": timecontroller.text.trim(),
        "startTime": startTimecontroller.text.trim(),
        "endTime": endTimecontroller.text.trim(),
        "category": selectedCategory,
      }),
    );
    if (response.statusCode == 200) {
      print('response.statuscode');
      // _data.add(jsonDecode(response.body));
      // _foundTasks=List.from(_data);
      //  ScaffoldMessenger.of(context).showSnackBar(
      //    SnackBar(
      //      padding: EdgeInsets.symmetric(
      //        horizontal: 10,
      //        vertical: 10,
      //      ),
      //      backgroundColor: CustomColors.surface(context),
      //      content: Row(
      //        children: [
      //          Icon(Icons.thumb_up, color: Colors.blue),
      //          SizedBox(width: 10),
      //          Expanded(
      //            child: Text('Task Created Successfully',
      //              style: TextStyle(
      //                color:CustomColors.text(context),
      //              ),
      //            ),
      //          ),
      //        ],
      //      ),
      //    ),
      //  );
      notifyListeners();
    }
  }

  Future<bool> deleteData(String id) async {
    final response = await http.delete(
      Uri.parse(
        'https://6a34f1e68248ee962fa5d77c.mockapi.io/api/jyoti/todo/$id',
      ),
    );

    if (response.statusCode == 200) {
      _data.removeWhere((task) => task['id'] == id);
      _foundTasks.removeWhere((task) => task['id'] == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> updateData(
    BuildContext context,
    String id,
    String title,
    String description,
    String date,
    String category,
    String startTime,
    String endTime,
  ) async {
    http.Response response = await http.put(
      Uri.parse(
        'https://6a34f1e68248ee962fa5d77c.mockapi.io/api/jyoti/todo/$id',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'description': description,
        'date': date,
        'category': category,
        'startTime': startTime,
        'endTime': endTime,
      }),
    );
    if (response.statusCode == 200) {
      await getData();
      notifyListeners();
      return true;
    } else {
      return false;
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> getUserData() async {
    final user = supabase.auth.currentUser;

    print("Current User: ${user?.id}");

    if (user == null) return;

    final data = await supabase
        .from('users')
        .select('name, email, profile')
        .eq('id', user.id)
        .single();

    print("Fetched Data: $data");

    _dataa = data;

    notifyListeners();
  }

  // Future<String?> getUserRole() async {
  //   final user = supabase.auth.currentUser;
  //
  //   if (user == null) return null;
  //
  //   final data = await supabase
  //       .from('users')
  //       .select('role')
  //       .eq('id', user.id)
  //       .single();
  //
  //   return data['role'];
  // }
}
