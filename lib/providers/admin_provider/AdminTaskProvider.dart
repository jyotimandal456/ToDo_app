import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminTaskProvider extends ChangeNotifier {
  TextEditingController _titleController = TextEditingController();
  TextEditingController get titleController => _titleController;

  TextEditingController _descriptionController = TextEditingController();
  TextEditingController get descriptionController => _descriptionController;

  final SupabaseClient supabase = Supabase.instance.client;
  List<Map<String, dynamic>> taskList = [];
  final List<String> statuses = ["Pending", "In Progress", "Completed"];
  String? selectedEmployee;

  String selectedPriority = "Medium";

  String selectedStatus = "Pending";

  String selectedCategory = "Development";

  DateTime? selectedDate;

  bool isLoading = false;
  Future<void> assignTask(BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();
      final user = supabase.auth.currentUser;
      await supabase.from('tasks').insert({
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'assigned_to': selectedEmployee,
        "status": selectedStatus,
        "category": selectedCategory,
        "due_date": selectedDate?.toIso8601String(),
        "created_by": user?.id,
      });
      await fetchTasks();
      titleController.clear();
      descriptionController.clear();
      selectedEmployee = null;
      selectedPriority = "Medium";
      selectedStatus = "Pending";
      selectedCategory = "Development";
      selectedDate = null;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Task Created Successfully")));
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTasks() async {
    try {
      final data = await supabase.from("tasks").select()
          .order("created_at", ascending: false);
      taskList = List<Map<String, dynamic>>.from(data);

      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  final List<String> employees = [
    "Prasuna Dahal",
    "Jyoti Mandal",
    "Priya Jha",
    "Prashansha B",
  ];
  final List<String> categories = [
    "Development",
    "Design",
    "Testing",
    "Marketing",
  ];

  void changeEmployee(String? value) {
    selectedEmployee = value;
    notifyListeners();
  }

  void changePriority(String value) {
    selectedPriority = value;
    notifyListeners();
  }

  void changeStatus(String? value) {
    selectedStatus = value!;
    notifyListeners();
  }

  void changeCategory(String? value) {
    selectedCategory = value!;
    notifyListeners();
  }

  Future<void> pickDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      selectedDate = picked;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
