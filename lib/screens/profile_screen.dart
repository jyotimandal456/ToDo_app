import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/Colors/custom_colors.dart';
import 'package:untitled/providers/userProvider/home_provider.dart';
import 'package:untitled/screens/Introscreen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profile"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Consumer<HomeProvider>(
          builder: (context, provider, _) {
            return Column(
              children: [
                SizedBox(height: 30),
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 65,
                      backgroundColor: CustomColors.shadow(context),
                      backgroundImage: provider.profileImage != null
                          ? MemoryImage(provider.profileImage!)
                          : provider.dataa['image'] != null
                          ? NetworkImage(provider.dataa['image'])
                          : NetworkImage(
                        'https://img.magnific.com/premium-vector/default-avatar-profile-icon-social-media-user-image-gray-avatar-icon-blank-profile-silhouette-vector-illustration_561158-3467.jpg?semt=ais_hybrid&w=740&q=80',
                      ),
                    ),

                    Positioned(
                      bottom: -9,
                      left: 70,
                      child: IconButton(
                        onPressed: () {
                          provider.selectImage();
                        },
                        icon: Icon(
                          Icons.add_a_photo,
                          size: 25,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 5),

                Text(
                  provider.dataa['username'] ?? "",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  provider.dataa['email'] ?? "",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),

                SizedBox(height: 30),

                Card(
                  margin: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: Icon(Icons.person_outline),
                    title: Text("Edit Profile"),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),
                    onTap: () {},
                  ),
                ),

                Card(
                  margin: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: Icon(Icons.notifications_outlined),
                    title: Text("Notifications"),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),
                    onTap: () {},
                  ),
                ),

                Card(
                  margin: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: Icon(Icons.lock_outline),
                    title: Text("Privacy"),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),
                    onTap: () {},
                  ),
                ),

                Card(
                  margin: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: Icon(Icons.settings_outlined),
                    title: Text("Logout"),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),
                    onTap: () async {
                      await provider.logout();

                      Navigator.pushAndRemoveUntil(context,
                        MaterialPageRoute(builder: (context) => Homescreen(),), (route) => false,
                      );
                    },
                  ),
                ),

                SizedBox(height: 30),
              ],
            );
          },
        ),
      ),
    );
  }
}