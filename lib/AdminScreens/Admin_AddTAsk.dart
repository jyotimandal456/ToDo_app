import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/Colors/custom_colors.dart';
import 'package:untitled/providers/admin_provider/AdminTaskProvider.dart';
import 'package:untitled/providers/admin_provider/supabase_provider.dart';

class AdminAddTask extends StatelessWidget {
  const AdminAddTask({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AdminTaskProvider>(context);

    return Scaffold(
      backgroundColor:  CustomColors.background(context),

      appBar: AppBar(
        backgroundColor:CustomColors.appBar(context),
        elevation: 0,
        leading:  BackButton(),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:  [
            Text(
              "Create Task",
              style: TextStyle(
                color:CustomColors.text(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "Assign work to your team",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          Consumer<SupabaseProvider>(builder: (context,Provider,_){
            return   Padding(
            padding: EdgeInsets.only(right: 15),
            child: CircleAvatar(
            radius: 20,
            backgroundImage: Provider.userData["profile"] != null &&
            Provider.userData["profile"].toString().isNotEmpty
            ? NetworkImage(Provider.userData["profile"])
                : null,
            child: Provider.userData["profile"] == null ||
            Provider.userData["profile"].toString().isEmpty
            ? Icon(Icons.person, size: 40)
            : null,
            ),
            );
          },

          ),
        ],
      ),
      body: SingleChildScrollView(
        padding:  EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Task Title",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),

           SizedBox(height: 8),
            TextField(
              controller: provider.titleController,
              decoration: InputDecoration(
                hintText: "Enter task title",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
             SizedBox(height: 20),
            Text(
              "Description",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            TextField(
              controller: provider.descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Task Description",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Assign To",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: provider.selectedEmployee,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              hint:  Text("Select Employee"),
              items: provider.employees
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: provider.changeEmployee,
            ),

           SizedBox(height: 25),

            Text(
              "Priority",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),

           SizedBox(height: 10),

            Row(
              children: [
                Expanded(child: priorityChip(provider, "Low", Colors.green)),
                SizedBox(width: 10),
                Expanded(
                  child: priorityChip(provider, "Medium", Colors.deepPurple),
                ),
                 SizedBox(width: 10),
                Expanded(child: priorityChip(provider, "High", Colors.red)),
              ],
            ),

           SizedBox(height: 25),

            Text("Status", style: TextStyle(fontWeight: FontWeight.w600)),

            SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: provider.selectedStatus,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              items: provider.statuses
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: provider.changeStatus,
            ),

            SizedBox(height: 25),

            // Text(
            //   "Category",
            //   style: TextStyle(fontWeight: FontWeight.w600),
            // ),
            //
            // SizedBox(height: 8),
            //
            // DropdownButtonFormField<String>(
            //   value: provider.selectedCategory,
            //   decoration: InputDecoration(
            //     filled: true,
            //     fillColor: Colors.white,
            //     border: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(16),
            //     ),
            //   ),
            //   items: provider.categories
            //       .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            //       .toList(),
            //   onChanged: provider.changeCategory,
            // ),
            //
            // SizedBox(height: 25),

            Text("Due Date", style: TextStyle(fontWeight: FontWeight.w600)),

            SizedBox(height: 8),

            InkWell(
              onTap: () {
                provider.pickDate(context);
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month),

                    SizedBox(width: 12),

                    Text(
                      provider.selectedDate == null
                          ? "Select Date"
                          : "${provider.selectedDate!.day}/${provider.selectedDate!.month}/${provider.selectedDate!.year}",
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 40),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(0, 55),
                      backgroundColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () async {
                      await context.read<AdminTaskProvider>().assignTask(context);
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.add,color: Colors.white,),
                    label: Text("Asign",
                    style: TextStyle(color: Colors.white),),
                  ),
                ),

                SizedBox(width: 15),

                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(0, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {},
                    icon: Icon(Icons.save_outlined),
                    label: Text("Save Draft"),
                  ),
                ),
              ],
            ),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget priorityChip(provider, String title, Color color) {
    final selected = provider.selectedPriority == title;

    return InkWell(
      onTap: () => provider.changePriority(title),
      child: Container(
        height: 45,
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
