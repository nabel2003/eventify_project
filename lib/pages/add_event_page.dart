import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 

class AddEventPage extends StatefulWidget {
  const AddEventPage({super.key});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final _titleController = TextEditingController();
  final _dateController = TextEditingController(); 
  final _locController = TextEditingController();
  final _priceController = TextEditingController();
  
  
  String _cat = 'Music';
  final List<String> _categories = ["Music", "Sports", "Art", "Tech", "Food", "Others"];

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      //Formatting the date
      setState(() {
        _dateController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _submit() async {
    if (_titleController.text.isEmpty || _dateController.text.isEmpty || _priceController.text.isEmpty) return;

    await FirebaseFirestore.instance.collection('events').add({
      'title': _titleController.text.trim(),
      'date': _dateController.text.trim(),
      'location': _locController.text.trim(),
      'price': double.tryParse(_priceController.text) ?? 0.0,
      'category': _cat,
      'createdAt': Timestamp.now(),
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Event")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Title", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          
          //DATE PICKER FIELD 
          TextField(
            controller: _dateController,
            readOnly: true, 
            onTap: _pickDate, 
            decoration: const InputDecoration(
              labelText: "Date", 
              border: OutlineInputBorder(),
              suffixIcon: Icon(Icons.calendar_today),
            ),
          ),
          const SizedBox(height: 15),
          
          TextField(controller: _locController, decoration: const InputDecoration(labelText: "Location", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          
          TextField(controller: _priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price", border: OutlineInputBorder(), prefixText: "\$")),
          const SizedBox(height: 15),
          
          DropdownButtonFormField<String>(
            initialValue: _cat,
            decoration: const InputDecoration(labelText: "Category", border: OutlineInputBorder()),
            items: _categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _cat = v!),
          ),
          const SizedBox(height: 30),
          
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _submit, 
            child: const Text("Save Event")
          ),
        ],
      ),
    );
  }
}