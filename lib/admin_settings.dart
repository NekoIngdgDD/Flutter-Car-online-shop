import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSettings extends StatefulWidget {
  const AdminSettings({super.key});

  @override
  @override
  State<AdminSettings> createState() => _AdminSettingsState();
}

class _AdminSettingsState extends State<AdminSettings> {
  final emailController = TextEditingController();
  bool isLoading = false;
  List<Map<String, dynamic>> adminUsers = [];

  @override
  void initState() {
    super.initState();
    loadAdminUsers();
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> loadAdminUsers() async {
    setState(() {
      isLoading = true;
    });

    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection('user')
              .where('isAdmin', isEqualTo: true)
              .get();

      List<Map<String, dynamic>> admins = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        admins.add(data);
      }

      if (!mounted) return;
      setState(() {
        adminUsers = admins;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading admin users: $e');
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading admin users: $e')));
    }
  }

  Future<void> makeAdmin() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please enter an email address')));
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // First check if the user exists
      QuerySnapshot userSnapshot =
          await FirebaseFirestore.instance
              .collection('user')
              .where('email', isEqualTo: email)
              .limit(1)
              .get();

      if (userSnapshot.docs.isEmpty) {
        // User doesn't exist
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User with this email does not exist')),
        );
        setState(() {
          isLoading = false;
        });
        return;
      }

      // Update the user to be an admin
      await FirebaseFirestore.instance
          .collection('user')
          .doc(userSnapshot.docs.first.id)
          .update({'isAdmin': true});

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('User has been made an admin')));

      // Clear the text field
      emailController.clear();

      // Reload the admin list
      loadAdminUsers();
    } catch (e) {
      debugPrint('Error making admin: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error making admin: $e')));
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> removeAdmin(String userId) async {
    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection('user').doc(userId).update({
        'isAdmin': false,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Admin rights removed')));
      // Reload the admin list
      loadAdminUsers();
    } catch (e) {
      debugPrint('Error removing admin: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error removing admin: $e')));
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Admin Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Make a User Admin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: 'User Email',
                      hintText: 'Enter email address',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
                SizedBox(width: 16),
                ElevatedButton(
                  onPressed: isLoading ? null : makeAdmin,
                  child: Text('Make Admin'),
                ),
              ],
            ),
            SizedBox(height: 32),
            Text(
              'Current Admin Users',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Expanded(
              child:
                  isLoading
                      ? Center(child: CircularProgressIndicator())
                      : adminUsers.isEmpty
                      ? Center(child: Text('No admin users found'))
                      : ListView.builder(
                        itemCount: adminUsers.length,
                        itemBuilder: (context, index) {
                          final admin = adminUsers[index];
                          return ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                (admin['name'] ?? 'A')[0].toUpperCase(),
                              ),
                            ),
                            title: Text(admin['name'] ?? 'No name'),
                            subtitle: Text(admin['email'] ?? 'No email'),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => removeAdmin(admin['id']),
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
