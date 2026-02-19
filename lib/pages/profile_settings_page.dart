import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'edit_profile_page.dart'; 
import '../main.dart'; 

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Me"), 
        automaticallyImplyLeading: false
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          //PROFILE HEADER
          CircleAvatar(
            radius: 40, 
            child: Text(
              user?.email?[0].toUpperCase() ?? "U", 
              style: const TextStyle(fontSize: 30)
            )
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              user?.email ?? "Guest", 
              style: const TextStyle(fontSize: 18)
            )
          ),
          const SizedBox(height: 30),

          //ADMIN
          ListTile(
            leading: const Icon(Icons.add_circle, color: Colors.orange),
            title: const Text(
              "Admin: Add Event", 
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.orange),
            onTap: () => Navigator.pushNamed(context, '/add_event'),
          ),
          const Divider(),

          //ACCOUNT SETTINGS
          ListTile(
            leading: const Icon(Icons.person), 
            title: const Text("Edit Profile"), 
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const EditProfilePage())
              );
            }
          ),

          //DARK MODE
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (context, mode, child) {
              return ListTile(
                leading: const Icon(Icons.dark_mode),
                title: const Text("Dark Mode"),
                trailing: Switch(
                  value: mode == ThemeMode.dark,
                  activeThumbColor: Colors.deepPurple,
                  onChanged: (val) {
                    // This the global
                    themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                  },
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.notifications), 
            title: const Text("Notifications"), 
            onTap: (){}
          ),
          
          const Divider(),

          // --- LOGOUT ---
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/welcome', (route) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}