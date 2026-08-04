import 'package:flutter/material.dart';

class AdminProvider extends ChangeNotifier {
  List<Map<String, dynamic>> recentTasks = [
    {
      "title": "Finalize UI Mockups",
      "discription":'this is demo1',
      "employee": "Prasuna Dahal",
      "status": "In Progress",
      "statusColor": Colors.blue,
      "priority": "High",
      "priorityColor": Colors.red,
      "Due date": "2h left",

    },
    {
      "title": "API Integration",
      "discription":'this is demo2',
      "employee": "Jyoti M",
      "status": "Completed",
      "statusColor": Colors.green,
      "priority": "Medium",
      "priorityColor": Colors.orange,
      "Due date": "Done",
    },
    {
      "title": "Testing Dashboard",
      "discription":'this is demo3',
      "employee": "Priya Jha",
      "status": "Pending",
      "statusColor": Colors.orange,
      "priority": "Low",
      "priorityColor": Colors.green,
      "time": "Tomorrow",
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
