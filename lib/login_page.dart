import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_page.dart';
import 'admin_page.dart';
import 'package:flutter/foundation.dart';
import 'admin_util.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  @override
  State<LoginPage> createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  bool isLogin = true; // true Login, false Register
  final nameCon = TextEditingController();
  final ageCon = TextEditingController();
  final emailCon = TextEditingController();
  final passwordCon = TextEditingController();

  void submit() async {
    final name = nameCon.text.trim();
    final age = ageCon.text.trim();
    final email = emailCon.text.trim();
    final password = passwordCon.text.trim();

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Амжилттай нэвтэрлээ!")));
        await checkUserAndNavigate(FirebaseAuth.instance.currentUser!.uid);
      } else {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        // store user data in firestore
        await FirebaseFirestore.instance
            .collection('user')
            .doc(credential.user!.uid)
            .set({'name': name, 'age': int.tryParse(age) ?? 0, 'email': email});
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Амжилттай бүртгэгдлээ!")));
        await checkUserAndNavigate(credential.user!.uid);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Алдаа: ${e.toString()}")));
    }
  }

  Future<void> checkUserAndNavigate(String userId) async {
    try {
      DocumentSnapshot userDoc =
          await FirebaseFirestore.instance.collection('user').doc(userId).get();

      if (userDoc.exists) {
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
        bool isAdmin = userData['isAdmin'] == true;

        if (!mounted) return;
        if (isAdmin) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => AdminPage()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
          );
        }
      } else {
        // If the user document doesn't exist in Firestore yet
        // (could happen if auth exists but Firestore doc doesn't)
        await FirebaseFirestore.instance.collection('user').doc(userId).set({
          'email': FirebaseAuth.instance.currentUser?.email,
          'isAdmin': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      }
    } catch (e) {
      debugPrint('Error checking user type: $e');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Нэвтрэх/Бүртгүүлэх")),
      body: ListView(
        padding: EdgeInsets.all(16.0),
        children: [
          if (!isLogin) ...[
            TextFormField(
              decoration: InputDecoration(
                labelText: "Нэр",
                border: OutlineInputBorder(),
              ),
              controller: nameCon,
            ),
            SizedBox(height: 12),
            TextFormField(
              decoration: InputDecoration(
                labelText: "Нас",
                border: OutlineInputBorder(),
              ),
              controller: ageCon,
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 12),
          ],
          TextFormField(
            decoration: InputDecoration(
              labelText: "И-мэйл",
              border: OutlineInputBorder(),
            ),
            controller: emailCon,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: 12),
          TextFormField(
            decoration: InputDecoration(
              labelText: "Нууц үг",
              border: OutlineInputBorder(),
            ),
            controller: passwordCon,
            obscureText: true,
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: submit,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 50),
              backgroundColor: Colors.blue,
            ),
            child: Text(
              isLogin ? "Нэвтрэх" : "Бүртгүүлэх",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
          SizedBox(height: 12),
          TextButton(
            onPressed: () {
              setState(() {
                isLogin = !isLogin;
              });
            },
            child: Text(
              isLogin
                  ? "Бүртгэл байхгүй юу? Энд дарж бүртгүүлнэ үү"
                  : "Бүртгэлтэй юу? Энд дарж нэвтэрнэ үү",
              style: TextStyle(fontSize: 16),
            ),
          ),
          // Only show in debug mode for admin setup
          if (kDebugMode)
            TextButton(
              onPressed: () async {
                final email = emailCon.text.trim();
                if (email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please enter an email first')),
                  );
                  return;
                }

                await AdminUtil.setFirstAdmin(email);

                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Admin access granted to: $email')),
                );
              },
              child: Text('DEBUG: Make Admin'),
            ),
        ],
      ),
    );
  }
}
