import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AdminUtil {
  static Future<void> setFirstAdmin(String email) async {
    try {
      // Find the user with this email
      QuerySnapshot userSnapshot =
          await FirebaseFirestore.instance
              .collection('user')
              .where('email', isEqualTo: email)
              .limit(1)
              .get();

      if (userSnapshot.docs.isEmpty) {
        debugPrint('User with email $email not found');
        return;
      }

      // Set this user as an admin
      await FirebaseFirestore.instance
          .collection('user')
          .doc(userSnapshot.docs.first.id)
          .update({'isAdmin': true});

      debugPrint('First admin set successfully: $email');
    } catch (e) {
      debugPrint('Error setting first admin: $e');
    }
  }
}
