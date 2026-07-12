import 'dart:convert';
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
import 'package:untitled/screens/loginScreen.dart';
import 'package:untitled/screens/mainscreen.dart';

class HomeProvider extends ChangeNotifier {
  final Dio dio = Dio();
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  List<dynamic> _data = [];
  List<dynamic> get data => _data;
  // String? _userId;
  // String? get userId=>_userId;
  // String? _token;
  // String? get token=>_token;
  String? _accessToken;
  String? get acessToken =>_accessToken;
  String? _refreshToken;
  String? get refreshToken =>_refreshToken;
  Map<String,dynamic> _dataa={};
  Map<String,dynamic> get dataa=>_dataa;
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

  TextEditingController _startTimecontroller= TextEditingController();
  TextEditingController  get startTimecontroller => _startTimecontroller;

  TextEditingController _endTimecontroller=TextEditingController();
  TextEditingController get endTimecontroller => _endTimecontroller;

  static final HomeProvider _instance = HomeProvider();
  static HomeProvider get instance => _instance;

  Future<bool> login(
      String username,
      String password,
      BuildContext context,
      ) async {
    try {
      Response response = await dio.post(
        "https://dummyjson.com/auth/login",
        data: {
          "username": username,
          "password": password,
        },
      );

      _accessToken = response.data["accessToken"];
      _refreshToken = response.data["refreshToken"];
      await storage.write(
        key: "accessToken",
        value: _accessToken,
      );
      await storage.write(
        key: "refreshToken",
        value: _refreshToken,
      );

      notifyListeners();

      return true;
    } on DioException catch (e) {
      print(e.response?.data);
      return false;
    }
  }
  // void login(String username,String password,context) async{
  //   http.Response response =await http.post(Uri.parse("https://dummyjson.com/auth/login"),
  //       headers: {'content-type':'application/json'},
  //       body: jsonEncode({
  //         'username':username,
  //         'password':password,
  //
  //       })
  //   );
  //   if(response.statusCode==200||response.statusCode==201){
  //     final data=jsonDecode(response.body);
  //     _accessToken=data['accessToken'];
  //     setSession(_accessToken!);
  //     Navigator.push(context, MaterialPageRoute(builder: (context)=>Mainscreen()));
  //
  //   }else{
  //     ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //             backgroundColor: Colors.white,
  //             behavior: SnackBarBehavior.floating,
  //             margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 110,left: 16,right: 16),
  //             shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(15)),
  //             content: Row(
  //               children: [
  //                 Icon(Icons.check_circle, color: Color(0xFF84C5A5)),
  //                 SizedBox(width: 10),
  //                 Text('Don\'t use my app',style: TextStyle(color:Colors.black)),
  //               ],
  //             )
  //         ),
  //     );
  //   }
  //   notifyListeners();
  //   print(username);
  //   print(password);
  //   print(response.statusCode);
  //   print(_accessToken);
  // }

  // void login(String username, String password, context) async {
  //   final response = await http.post(Uri.parse('https://dummyjson.com/auth/login'),
  //     headers: {'Content-Type': 'application/json'},
  //     body: jsonEncode({
  //       "username": username,
  //       "password": password,
  //     }),
  //   );
  //   if (response.statusCode == 200) {
  //
  //     Navigator.push(context, MaterialPageRoute(builder: (context)=> Mainscreen())
  //     );
  //   }
  //   print(response.statusCode);
  //   print(username);
  //   print(password);
  //   print(response.body);
  //   notifyListeners();
  // }

  Future<void> fetchProfile() async {
    Response response = await dio.get(
      "https://dummyjson.com/auth/me",
    );

    _dataa = response.data;

    notifyListeners();
  }

  Future<void> setSession(String accessToken) async {
    await storage.write(
      key: "accessToken",
      value: accessToken,
    );

    notifyListeners();
  }
  Future<void> loadSession() async {
    _accessToken = await storage.read(key: "accessToken");
    _refreshToken = await storage.read(key: "refreshToken");

    notifyListeners();
  }
  Future<void> logout(BuildContext context) async {
    _accessToken = null;
    _refreshToken = null;
    _dataa.clear();

    await storage.deleteAll();

    notifyListeners();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(),
      ),
          (route) => false,
    );
  }

  Future<bool> refreshTokenn() async {
    try {
      final refreshToken = await storage.read(key: "refreshToken");

      if (refreshToken == null) {
        return false;
      }

      final response = await dio.post(
        "https://dummyjson.com/auth/refresh",
        data: {
          "refreshToken": refreshToken,
        },
      );

      _accessToken = response.data["accessToken"];

      await storage.write(
        key: "accessToken",
        value: _accessToken,
      );

      notifyListeners();

      return true;
    } on DioException catch (e) {
      print(e.response?.data);
      return false;
    }
  }

  Future<bool> isLoggedIn() async {
    await loadSession();
    return _accessToken != null;
  }

  void toast() {
    Fluttertoast.showToast(
      msg: 'Task created Successfully',
    );
  }

  Uint8List? profileImage;

  Future<Uint8List?> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();

    final XFile? file = await picker.pickImage(source: source);

    if (file != null) {
      return await file.readAsBytes();
    }

    return null;
  }

  Future<void> selectImage() async {
    profileImage = await pickImage(ImageSource.gallery);
    notifyListeners();
  }

  // List<dynamic> get todayHabits {
  //   final now = DateTime.now();
  //
  //   return _data.where((task) {
  //     String? date = task['date'];
  //
  //     if (date == null || date.isEmpty) {
  //       return false;
  //     }
  //
  //     try {
  //       List<String> parts = date.split('/');
  //
  //       if (parts.length != 3) {
  //         return false;
  //       }
  //
  //       int day = int.parse(parts[0]);
  //       int month = int.parse(parts[1]);
  //       int year = int.parse(parts[2]);
  //
  //       return day == now.day &&
  //           month == now.month &&
  //           year == now.year;
  //     } catch (e) {
  //       return false;
  //     }
  //   }).toList();
  // }

  // void toggleTask(Map<String>,dynamic) {
  //   task['isCompleted']=!(task['isCompleted']?? false);
  //   notifyListeners();
  // }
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
    DateTime? dateTime = await showOmniDateTimePicker(context: context,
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
    setupInterceptor();
  }
  void setupInterceptor() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          print("===== REQUEST =====");
          print("URL: ${options.uri}");
          print("Method: ${options.method}");

          final token = await storage.read(key: "accessToken");
          print("Token: $token");
          if (token != null) {
            options.headers["Authorization"] = "Bearer $token";
          }
          print("Headers: ${options.headers}");
          handler.next(options);
        },

        onResponse: (response, handler) {
          print("===== RESPONSE =====");
          print("Status: ${response.statusCode}");
          print("Data: ${response.data}");

          handler.next(response);
        },

        onError: (e, handler) {
          print("===== ERROR =====");
          print(e.response?.statusCode);
          print(e.message);

          handler.next(e);
        },
      ),
    );
  }

  void runFilter(String enteredKeyword) {
    if (enteredKeyword.trim().isEmpty) {
      _foundTasks = List.from(_data);
    } else {
      _foundTasks = data.where((task) {
        return task['title'].toString().toLowerCase().contains(enteredKeyword.toLowerCase());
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
    _data.add(
        {
          "title": title,
          "description": description,
          "date": date,
          "start":start,
          "end":end,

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
    http.Response response = await http.get(Uri.parse('https://6a34f1e68248ee962fa5d77c.mockapi.io/api/jyoti/todo'));
    _data = jsonDecode(response.body);
    _foundTasks = List<dynamic>.from(_data);
    notifyListeners();
    print(_foundTasks);

  }

  Future<void> postData(BuildContext context) async {
    http.Response response = await http.post(Uri.parse('https://6a34f1e68248ee962fa5d77c.mockapi.io/api/jyoti/todo'),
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
    if(response.statusCode==200){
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
      Uri.parse('https://6a34f1e68248ee962fa5d77c.mockapi.io/api/jyoti/todo/$id',),);

    if (response.statusCode == 200) {
      _data.removeWhere((task) => task['id'] == id);
      _foundTasks.removeWhere((task) => task['id'] == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> updateData(BuildContext context,
      String id,
      String title,
      String description,
      String date,
      String category,
      String startTime,
      String endTime,

      ) async {
    http.Response response = await http.put(
      Uri.parse('https://6a34f1e68248ee962fa5d77c.mockapi.io/api/jyoti/todo/$id',),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'description': description,
        'date': date,
        'category':category,
        'startTime':startTime,
        'endTime':endTime,

      }),
    );
    if (response.statusCode == 200) {await getData();
      notifyListeners();
      return true;
    }else{
      return false;
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
  // static final SessionController _instance=SessionController();
  // static SessionController get instance =>_instance;
  //
  // String? userId;
  // String? token;
  // DateTime? expiryData;
  //
  // void setSession(String userId,String token,DateTime expiryData) async {
  //   this.userId;
  //   this. token;
  //   this.expiryData;
  //
  //   const storage = FlutterSecureStorage();
  //   await storage.write(key: 'userId', value: userId);
  //   await storage.write(key: 'expiryData', value: expiryData.toIso8601String());
  // }
}






