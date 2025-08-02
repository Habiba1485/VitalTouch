import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmergencyContactsPage extends StatefulWidget {
  const EmergencyContactsPage({super.key});

  @override
  _EmergencyContactsPageState createState() => _EmergencyContactsPageState();
}

class _EmergencyContactsPageState extends State<EmergencyContactsPage> {
  final TextEditingController _controller = TextEditingController();
  List<String> contacts = [];

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  void loadContacts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      contacts = prefs.getStringList('emergency_contacts') ?? [];
    });
  }

  void saveContacts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('emergency_contacts', contacts);
  }

  void _addContact() async {
    String number = _controller.text.trim();
    if (number.isNotEmpty) {
      setState(() {
        contacts.add(number);
        _controller.clear();
      });
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setStringList('emergency_contacts', contacts);
    }
  }

  void _removeContact(int index) async {
    setState(() {
      contacts.removeAt(index);
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setStringList('emergency_contacts', contacts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Emergency Contacts")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Enter phone number",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _addContact,
              icon: const Icon(Icons.add),
              label: const Text("Add Contact"),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: contacts.isEmpty
                  ? const Center(child: Text("No contacts added yet"))
                  : ListView.builder(
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: const Icon(Icons.phone),
                          title: Text(contacts[index]),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Color.fromARGB(255, 120, 146, 192),
                            ),
                            onPressed: () => _removeContact(index),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
