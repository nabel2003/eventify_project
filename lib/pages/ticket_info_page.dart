import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TicketInfoPage extends StatelessWidget {
  final Map<String, dynamic> ticketData;
  final String ticketId;

  const TicketInfoPage({super.key, required this.ticketData, required this.ticketId});

  Future<void> _cancelTicket(BuildContext context) async {
    //Show Confirmation Dialog
    bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Cancel Ticket?"),
        content: const Text("Are you sure you want to cancel? This ticket will be permanently removed from your account."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("No")),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true), 
            child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );

    if (confirm != true) return;

    //Delete from Database
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('my_tickets')
            .doc(ticketId)
            .delete(); 
        
        if (context.mounted) {
          Navigator.pop(context); 
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ticket cancelled and removed.")));
        }
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ticket Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // QR CODE
            Container(
              height: 200, width: 200,
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.network(
                'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${ticketData['eventName']}-$ticketId',
                fit: BoxFit.cover,
                loadingBuilder: (ctx, child, progress) => progress == null ? child : const Center(child: CircularProgressIndicator()),
                errorBuilder: (ctx, err, stack) => const Icon(Icons.error),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Scan this at the entrance", style: TextStyle(color: Colors.grey)),
            
            const SizedBox(height: 40),
            
            //DETAILS BOX
            Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                
                color: Theme.of(context).cardColor, 
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
                ]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ticketData['eventName'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  
                  
                  _buildDetailRow(Icons.calendar_today, ticketData['date']),
                  const SizedBox(height: 10),
                  _buildDetailRow(Icons.attach_money, "${ticketData['price']}"),
                  const SizedBox(height: 10),
                  _buildDetailRow(Icons.info_outline, ticketData['status']),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            //CANCEL BUTTON
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _cancelTicket(context),
                icon: const Icon(Icons.delete_forever),
                label: const Text("Cancel Ticket"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper for code clean
  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey), 
        const SizedBox(width: 10), 
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16)))
      ],
    );
  }
}