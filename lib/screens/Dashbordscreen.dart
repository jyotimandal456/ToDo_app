import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:untitled/Colors/custom_colors.dart';
import 'package:untitled/providers/admin_provider/supabase_provider.dart';
import 'package:untitled/providers/userProvider/home_provider.dart';
import 'package:untitled/screens/Introscreen.dart';
import 'package:untitled/screens/profile_screen.dart';
import 'package:untitled/widgets/calendar.dart';
import 'package:untitled/widgets/habitcard.dart';

import 'Task_screen.dart';

class Dashbordscreen extends StatefulWidget {
  Dashbordscreen({super.key});

  @override
  State<Dashbordscreen> createState() => _DashbordscreenState();
}

class _DashbordscreenState extends State<Dashbordscreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final homeProvider = context.read<HomeProvider>();
      final authProvider = context.read<SupabaseProvider>();

      await homeProvider.getData();
      await authProvider.getUserData();

      final employeeName = authProvider.userData["name"];

      if (employeeName != null) {
        await homeProvider.fetchAssignedTasks(employeeName);
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          Navigator.push(context, MaterialPageRoute(builder: (_)=> Homescreen()));
        }, icon:Icon(Icons.arrow_back)),
        titleSpacing: 16,
        centerTitle: false,
        backgroundColor:CustomColors.appBar(context),
        title: Text('Hello!',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
        ),
        actions: [
          Consumer<HomeProvider>(
            builder: (context,provider,_){
              return  IconButton(
                onPressed: (){
                 provider.toggleTheme();
                },
              icon:Icon(provider.isDarkMode?
              Icons.light_mode:Icons.dark_mode),
              );
            },
          ),
          SizedBox(width:15),
          Consumer<SupabaseProvider>(builder: (context,provider,_){
            return  Padding(
              padding:EdgeInsetsGeometry.only(right: 15),
              child:GestureDetector(
                onTap:(){
                 // provider.selectImage();
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>ProfileScreen(),));
                },

                child:CircleAvatar(
                  radius:20,
                  backgroundImage: provider.userData["profile"] != null &&
                      provider.userData["profile"].toString().isNotEmpty
                      ? NetworkImage(provider.userData["profile"])
                      : null,
                  child: provider.userData["profile"] == null ||
                      provider.userData["profile"].toString().isEmpty
                      ? Icon(
                    Icons.person,
                    size: 40,
                  )
                      : null,
                )

              ),

            );
          },

          ),
        ],
      ),
      body: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10,
        ),
        // decoration: BoxDecoration(
        //   image: DecorationImage(
        //     image: AssetImage('assets/img7.jpeg'),
        //     fit: BoxFit.cover,
        //   ),
        // ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
             // SizedBox(height: 20),
             // Calender(),
              SizedBox(height: 16),
              TextFormField(
                style: TextStyle(
                  color: CustomColors.text(context),
                ),
                onChanged: (value) {
                  Provider.of<HomeProvider>(context, listen: false).runFilter(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search By name',
                  prefixIcon: Icon(Icons.search,
                  color: CustomColors.subtitle(context),
                  ),
                  filled: true,
                  fillColor: CustomColors.surface(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Calender(),
              SizedBox(height: 16),
              Text(
                "Tasks",
                style: TextStyle(fontSize: 28,
                    fontWeight: FontWeight.bold,
                color: CustomColors.text(context)),
              ),
              SizedBox(height: 16),
              Consumer<HomeProvider>(
                builder: (context,provider,_){
                  return Expanded(
                    child: ListView.builder(
                      itemCount: provider.foundTasks.length,
                      itemBuilder: (context, index) {
                        final task = provider.foundTasks[index];
                        final originalIndex = provider.data.indexOf(task);
                        return Slidable(
                          key: ValueKey(index),
                          endActionPane: ActionPane(
                            motion:  StretchMotion(),
                            children: [
                              SlidableAction(
                                onPressed: (context) async{
                                     final task = provider.foundTasks[index];
                                    // await provider.updateData(task['id']);
                                  provider.controller.text = task['title']?.toString() ?? '';
                                  provider.descriptionController.text = task['description']?.toString() ?? '';
                                  provider.datecontroller.text = task['due_date']?.toString() ?? '';
                                  provider.startTimecontroller.text = task['priority']?.toString() ?? '';
                                  provider.endTimecontroller.text = task['status']?.toString() ?? '';
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => TaskScreen(editIndex: index,taskId:task['id']),

                                    ),
                                  );
                                },
                                icon: Icons.edit,
                                label: 'Edit',
                                backgroundColor:CustomColors.surface(context),
                                foregroundColor: Colors.green,
                              ),
                              SlidableAction(
                                onPressed: (context) async {
                                  final task = provider.foundTasks[index];
                                  showDialog(context: context, builder: (context){
                                    return AlertDialog(
                                      content: Text('Are you sure?',
                                      style: TextStyle(fontSize: 20,
                                      fontWeight: FontWeight.w600),
                                      ),
                                      actions: [
                                        TextButton(onPressed: (){
                                        Navigator.pop(context);
                                        }, child:Text('Cancel'),
                                        ),
                                        SizedBox(width: 10,),
                                        TextButton(onPressed: () async {
                                          final task = provider.foundTasks[index];
                                           await provider.deleteData(task['id']);
                                          Navigator.pop(context);
                                        },
                                            child:Text('Sure'))
                                      ],
                                    );
                                  });
                                },
                                backgroundColor: CustomColors.surface(context),
                                icon: Icons.delete,
                                label: 'Delete',
                                foregroundColor: Colors.red,
                              ),
                            ],
                          ),
                          child: Card(
                            shadowColor: CustomColors.shadow(context),
                            color: CustomColors.surface(context),
                            child:ListTile(
                              isThreeLine: true,
                              title: Text(provider.foundTasks[index]['title']?.toString() ?? '',),
                              subtitle:   Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(provider.foundTasks[index]['description']?.toString() ?? ''),
                                  SizedBox(height: 20,),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.withOpacity(.25),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(provider.foundTasks[index]['status']?.toString() ?? '',
                                    style: TextStyle(color:Colors.deepPurple),),
                                  ),

                                ],
                              ),
                              trailing: Column(
                                children: [
                                  Expanded(
                                    child: Text(
                                      task["due_date"] != null
                                          ? DateFormat("dd MMM yyyy").format(
                                        DateTime.parse(task["due_date"]),
                                      )
                                          : "",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: CustomColors.shadow(context),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(provider.foundTasks[index]['priority']?.toString() ?? '',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
