import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventDetailsPage extends StatefulWidget {
  final Map<String, dynamic> eventData;
  final String eventId;

  const EventDetailsPage({super.key, required this.eventData, required this.eventId});

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  bool _isFavorite = false;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  //favorited??
  Future<void> _checkFavorite() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('favorites').doc(widget.eventId).get();
    if (mounted) setState(() => _isFavorite = doc.exists);
  }

  Future<void> _toggleFavorite() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('favorites').doc(widget.eventId);
    
    if (_isFavorite) {
      await ref.delete();
    } else {
      await ref.set(widget.eventData);
    }
    setState(() => _isFavorite = !_isFavorite);
  }

  Future<void> _buyTickets() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    showDialog(context: context, barrierDismissible: false, builder: (ctx) => const Center(child: CircularProgressIndicator()));

    try {
      final batch = FirebaseFirestore.instance.batch();
      
      for (int i = 0; i < _quantity; i++) {
        var docRef = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('my_tickets').doc();
        batch.set(docRef, {
          'eventName': widget.eventData['title'],
          'date': widget.eventData['date'],
          'price': widget.eventData['price'],
          'status': 'Active',
          'purchaseTime': Timestamp.now(),
        });
      }
      
      await batch.commit();

      if (mounted) {
        Navigator.pop(context); 
        showDialog(context: context, builder: (ctx) => AlertDialog(
          title: const Text("Success"), 
          content: Text("You purchased $_quantity tickets! Check your 'Tickets' tab."),
          actions: [TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text("OK"))],
        ));
      }
    } catch (e) {
      if(mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double price = (widget.eventData['price'] is int) 
        ? (widget.eventData['price'] as int).toDouble() 
        : (widget.eventData['price'] as double);
    double totalPrice = price * _quantity;

    return Scaffold(
      
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 250.0,
                  floating: false,
                  pinned: true,
                  actions: [
                    IconButton(
                      icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, color: _isFavorite ? Colors.red : Colors.white),
                      onPressed: _toggleFavorite,
                    )
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Hero(
                      tag: widget.eventId, // Matches Browse Page tag
                      child: Image.network(
                        'https://picsum.photos/seed/${widget.eventId}/800/400',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // BADGES
                        Row(children: [
                          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(5)), child: const Text("9.8 Deal Score", style: TextStyle(color: Colors.white, fontSize: 12))),
                          const SizedBox(width: 10),
                          const Icon(Icons.verified, size: 16, color: Colors.blue),
                          const SizedBox(width: 4),
                          const Text("Verified Event", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                        ]),
                        
                        const SizedBox(height: 20),
                        Text(widget.eventData['title'], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Row(children: [const Icon(Icons.calendar_today, size: 16, color: Colors.grey), const SizedBox(width: 5), Text("${widget.eventData['date']}")]),
                        const SizedBox(height: 5),
                        Row(children: [const Icon(Icons.location_on, size: 16, color: Colors.grey), const SizedBox(width: 5), Text("${widget.eventData['location']}")],),
                        
                        const SizedBox(height: 25),
                        const Text("About", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Text(
                          "Join us for ${widget.eventData['title']}! This is going to be an unforgettable experience happening at ${widget.eventData['location']}. Secure your spot now.",
                          style: TextStyle(color: Colors.grey[700], height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0,-5))],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Quantity
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => setState(() { if(_quantity>1) _quantity--; })),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 15), child: Text("$_quantity Ticket(s)", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                      IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() { if(_quantity<10) _quantity++; })),
                    ],
                  ),
                  const SizedBox(height: 15),
                  
                  // Total & Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Total Price", style: TextStyle(fontSize: 12, color: Colors.grey)),
                          Text("\$${totalPrice.toStringAsFixed(2)}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: _buyTickets,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple, 
                          foregroundColor: Colors.white, 
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                        ),
                        child: const Text("Checkout", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}