import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> cartItems = [];
  double totalAmount = 0;

  @override
  void initState() {
    super.initState();
    fetchCartItems();
  }

  void fetchCartItems() async {
    setState(() {
      isLoading = true;
    });

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection('carts')
              .where('userId', isEqualTo: userId)
              .get();

      List<Map<String, dynamic>> items = [];
      double total = 0;

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        items.add(data);
        total += (data['price'] ?? 0) * (data['quantity'] ?? 1);
      }

      if (!mounted) return;
      setState(() {
        cartItems = items;
        totalAmount = total;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching cart: $e');
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  void updateQuantity(String cartItemId, int newQuantity) async {
    if (newQuantity <= 0) {
      // If quantity is 0 or less, remove the item
      removeItem(cartItemId);
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('carts')
          .doc(cartItemId)
          .update({'quantity': newQuantity});

      // Update local cart data
      fetchCartItems();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating quantity: $e')));
    }
  }

  void removeItem(String cartItemId) async {
    try {
      await FirebaseFirestore.instance
          .collection('carts')
          .doc(cartItemId)
          .delete();

      // Update local cart data
      fetchCartItems();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Item removed from cart')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error removing item: $e')));
    }
  }

  void checkout() async {
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Your cart is empty')));
      return;
    }

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You must be logged in to checkout')),
        );
        return;
      }

      // Get user information
      DocumentSnapshot userDoc =
          await FirebaseFirestore.instance.collection('user').doc(userId).get();

      Map<String, dynamic> userData = {};
      if (userDoc.exists) {
        userData = userDoc.data() as Map<String, dynamic>;
      }

      // Create order in Firestore
      await FirebaseFirestore.instance.collection('orders').add({
        'userId': userId,
        'userName': userData['name'] ?? 'Unknown',
        'userEmail': userData['email'] ?? 'Unknown',
        'items':
            cartItems
                .map(
                  (item) => {
                    'productId': item['productId'],
                    'productName': item['productName'],
                    'price': item['price'],
                    'quantity': item['quantity'],
                  },
                )
                .toList(),
        'totalAmount': totalAmount,
        'status': 'Pending',
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Clear cart
      for (var item in cartItems) {
        await FirebaseFirestore.instance
            .collection('carts')
            .doc(item['id'])
            .delete();
      }

      // Update UI
      if (!mounted) return;
      setState(() {
        cartItems = [];
        totalAmount = 0;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Order placed successfully!')));

      // Navigate back to home
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error during checkout: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Shopping Cart')),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : cartItems.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 80,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Your cart is empty',
                      style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Continue Shopping'),
                    ),
                  ],
                ),
              )
              : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return Card(
                          margin: EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 16,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Product image could be added here if available
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['productName'] ??
                                            'Unknown product',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        '\$${item['price']?.toString() ?? '0.00'}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.blue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.remove),
                                      onPressed: () {
                                        int currentQty = item['quantity'] ?? 1;
                                        updateQuantity(
                                          item['id'],
                                          currentQty - 1,
                                        );
                                      },
                                      iconSize: 20,
                                    ),
                                    Text(
                                      '${item['quantity'] ?? 1}',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.add),
                                      onPressed: () {
                                        int currentQty = item['quantity'] ?? 1;
                                        updateQuantity(
                                          item['id'],
                                          currentQty + 1,
                                        );
                                      },
                                      iconSize: 20,
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => removeItem(item['id']),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          offset: Offset(0, -2),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '\$${totalAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: checkout,
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.infinity, 50),
                            backgroundColor: Colors.green,
                          ),
                          child: Text(
                            'Checkout',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
