import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class UserUtil {
  static Future<bool> isCurrentUserAdmin() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      DocumentSnapshot doc =
          await FirebaseFirestore.instance
              .collection('user')
              .doc(user.uid)
              .get();

      if (!doc.exists) return false;

      Map<String, dynamic> userData = doc.data() as Map<String, dynamic>;
      return userData['isAdmin'] == true;
    } catch (e) {
      debugPrint('Error checking admin status: $e');
      return false;
    }
  }
}
