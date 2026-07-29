import 'package:flutter/material.dart';

class AdminProvider extends ChangeNotifier {
  List<Map<String, dynamic>> recentTasks = [
    {
      "title": "Finalize UI Mockups",
      "employee": "Prasuna Dahal",
      "status": "In Progress",
      "statusColor": Colors.blue,
      "priority": "High",
      "priorityColor": Colors.red,
      "time": "2h left",
      // "image":
      // "https://i.pravatar.cc/150?img=32",
    },
    {
      "title": "API Integration",
      "employee": "Jyoti M",
      "status": "Completed",
      "statusColor": Colors.green,
      "priority": "Medium",
      "priorityColor": Colors.orange,
      "time": "Done",
     // "image": "https://i.pravatar.cc/150?img=15",
    },
    {
      "title": "Testing Dashboard",
      "employee": "Priya Jha",
      "status": "Pending",
      "statusColor": Colors.orange,
      "priority": "Low",
      "priorityColor": Colors.green,
      "time": "Tomorrow",
     // "image": "https://i.pravatar.cc/150?img=10",
    },
  ];
  final List<Map<String, dynamic>> Items = [
    {
      "title": "Employees",
      "value": "128",
      "icon": Icons.people,
      "color": Colors.blue,
    },
    {
      "title": "Tasks",
      "value": "452",
      "icon": Icons.assignment,
      "color": Colors.deepPurple,
    },
    {
      "title": "Completed",
      "value": "384",
      "icon": Icons.check_circle,
      "color": Colors.green,
    },
    {
      "title": "Pending",
      "value": "68",
      "icon": Icons.hourglass_bottom,
      "color": Colors.orange,
    },
  ];
}
