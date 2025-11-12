import 'package:cloud_firestore/cloud_firestore.dart';


class FirestoneService {
final FirebaseFirestore _db = FirebaseFirestore.instance;
final String collectionName = 'contacts'; 


Future<void> addContact(String name, String phone, String email, bool isFavorite) async {
await _db.collection(collectionName).add({
 'name': name,
 'phone': phone,
 'email': email,
 'favorite': isFavorite,
 'createdAt': FieldValue.serverTimestamp(), 
 });
}


Stream<QuerySnapshot> getContactsStream(){


 return _db.collection(collectionName).orderBy('createdAt', descending: true).snapshots();
}


Future<void> updateContact(String id, String name, String phone, String email, bool isFavorite) async {
 await _db.collection(collectionName).doc(id).update({
 'name': name,
'phone': phone,
 'email': email,
 'favorite': isFavorite,

 });
}


Future<void> deleteContact(String id) async {
 await _db.collection(collectionName).doc(id).delete();
}


Future<void> toggleFavoriteStatus(String id, bool currentStatus) async {
  await _db.collection(collectionName).doc(id).update({
    'favorite': !currentStatus,
  });
}

}
