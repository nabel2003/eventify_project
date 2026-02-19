import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'event_details_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _query = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Search Events"), automaticallyImplyLeading: false),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: "Search by title...", border: OutlineInputBorder()),
              onChanged: (val) => setState(() => _query = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance.collection('events').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                var docs = snapshot.data!.docs.where((doc) {
                  return doc['title'].toString().toLowerCase().contains(_query);
                }).toList();

                if (_query.isEmpty) return const Center(child: Text("Type to search..."));
                if (docs.isEmpty) return const Center(child: Text("No results."));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data();
                    return ListTile(
                      title: Text(data['title']),
                      subtitle: Text(data['date']),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => EventDetailsPage(eventData: data, eventId: docs[index].id)
                      )),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}