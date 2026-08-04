import 'package:flutter/material.dart';
import 'package:untitled/AdminScreens/Admin_AddTAsk.dart';
import 'package:untitled/AdminScreens/Admin_DashboardScreen.dart';
import 'package:untitled/AdminScreens/Admin_activityScreen.dart';

import '../Colors/custom_colors.dart';
import '../screens/Task_screen.dart';

class AdminMainscreen extends StatefulWidget {
  const AdminMainscreen({super.key});

  @override
  State<AdminMainscreen> createState() => _AdminMainscreenState();
}

class _AdminMainscreenState extends State<AdminMainscreen> {
  @override
  void initState() {
    super.initState();
  }

  final List<Widget> screens = [
    AdminDashboardscreen(),
    AdminActivityscreen(),
  ];
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // return Consumer<HomeProvider>(
    //   builder: (context,provider,_){
    return Scaffold(
      floatingActionButtonLocation:
          FloatingActionButtonLocation.miniCenterDocked,

      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: CustomColors.shadow(context),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          shape: CircleBorder(),
          backgroundColor: CustomColors.primary(context),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AdminAddTask()),
            );
          },
          child: Icon(
            Icons.add_rounded,
            color: CustomColors.subtitle(context),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      bottomNavigationBar: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        child: BottomAppBar(
          height: 63,
          shape: CircularNotchedRectangle(),
          notchMargin: 5,
          color: CustomColors.primary(context),
          child: SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(icon: Icons.home, index: 0),
                SizedBox(width: 40),
                _buildNavItem(icon: Icons.assignment, index: 1),
              ],
            ),
          ),
        ),
      ),
      body: screens[currentIndex],
    );
  }

  Widget _buildNavItem({required IconData icon, required int index}) {
    bool selected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          currentIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: selected
            ? BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              )
            : null,
        child: Icon(
          icon,
          color: selected ? Colors.black : Colors.white,
          size: 25,
        ),
      ),
    );
  }
}
