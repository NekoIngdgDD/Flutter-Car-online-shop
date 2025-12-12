import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUtil {
  static Future<void> setFirstAdmin(String email) async {
    try {
      // Find the user with this email
      QuerySnapshot userSnapshot = await FirebaseFirestore.instance
          .collection('user')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
          
      if (userSnapshot.docs.isEmpty) {
        print('User with email $email not found');
        return;
      }
      
      // Set this user as an admin
      await FirebaseFirestore.instance
          .collection('user')
          .doc(userSnapshot.docs.first.id)
          .update({'isAdmin': true});
          
      print('First admin set successfully: $email');
    } catch (e) {
      print('Error setting first admin: $e');
    }
  }
}