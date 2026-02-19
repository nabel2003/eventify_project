import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'event_details_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text("Login required"));

    return Scaffold(
      appBar: AppBar(title: const Text("Favorites"), automaticallyImplyLeading: false),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('users').doc(user.uid).collection('favorites').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No favorites yet."));

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var data = snapshot.data!.docs[index].data();
              return ListTile(
                leading: const Icon(Icons.favorite, color: Colors.red),
                title: Text(data['title']),
                subtitle: Text("Click to view details"),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => EventDetailsPage(eventData: data, eventId: snapshot.data!.docs[index].id)
                )),
              );
            },
          );
        },
      ),
    );
  }
}