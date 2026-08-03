import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/providers/admin_provider/Admin_provider.dart';
import 'package:untitled/providers/admin_provider/supabase_provider.dart';

import 'Admin_ProfileScreen.dart';

class AdminDashboardscreen extends StatefulWidget {
  const AdminDashboardscreen({super.key});

  @override
  State<AdminDashboardscreen> createState() => _AdminDashboardscreenState();
}

class _AdminDashboardscreenState extends State<AdminDashboardscreen> {
  Widget itemsCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(.15),
            child: Icon(icon, color: color),
          ),

          Spacer(),

          Text(
            value,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          Text(title, style: TextStyle(color: Colors.black)),
        ],
      ),
    );
  }

  Widget recentTaskCard(Map<String, dynamic> task) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: NetworkImage(task["image"] ?? ''),
          ),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task["title"],
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),

                SizedBox(height: 4),

                Text(task["employee"], style: TextStyle(color: Colors.grey)),

                SizedBox(height: 8),

                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: task["statusColor"].withOpacity(.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    task["status"],
                    style: TextStyle(
                      color: task["statusColor"],
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: task["priorityColor"].withOpacity(.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  task["priority"],
                  style: TextStyle(
                    color: task["priorityColor"],
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),

              SizedBox(height: 30),

              Text(
                task["time"],
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF6F7FB),

      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () {},
      //   // backgroundColor: Colors.indigo,
      //   icon: Icon(Icons.add),
      //   label: Text("Assign Task"),
      // ),

      body: Consumer<AdminProvider>(
        builder: (context, provider, child) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 150,
                pinned: true,
                floating: false,
                elevation: 0,

                // backgroundColor: Colors.indigo,
                leading: IconButton(onPressed: () {}, icon: Icon(Icons.menu)),

                actions: [
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.notifications_none, color: Colors.white),
                  ),
                ],

                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.only(left: 20, bottom: 18),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Consumer<SupabaseProvider>(
                        builder: (context, provider, _) {
                          return Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(right: 3),
                                child: IconButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AdminProfileScreen(),
                                      ),
                                    );
                                  },
                                  icon: CircleAvatar(
                                    radius: 20,
                                    backgroundImage: provider.userData["profile"] != null &&
                                        provider.userData["profile"].toString().isNotEmpty
                                        ? NetworkImage(provider.userData["profile"])
                                        : null,
                                    child: provider.userData["profile"] == null ||
                                        provider.userData["profile"].toString().isEmpty
                                        ? Icon(Icons.person, size: 40)
                                        : null,
                                  ),
                                ),
                              ),
                              Text(
                                provider.userData["name"] ?? "",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 3),
                      // Text(
                      //   "Manage your team efficiently",
                      //   style: TextStyle(fontSize: 12),
                      // ),
                    ],
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xff4F46E5), Color(0xff6366F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: 10)),
              SliverPadding(
                padding: EdgeInsets.all(16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = provider.Items[index];
                    return itemsCard(
                      icon: item["icon"],
                      title: item["title"],
                      value: item["value"],
                      color: item["color"],
                    );
                  }, childCount: provider.Items.length),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.2,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Recent Tasks",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(onPressed: () {}, child: Text("View All")),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 270,
                  child: ListView.builder(
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: provider.recentTasks.length,
                    itemBuilder: (context, index) {
                      final task = provider.recentTasks[index];
                      return recentTaskCard(task);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
