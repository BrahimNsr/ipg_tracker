import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/location_model.dart';
import '../models/user_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _locationsRef => 
      _firestore.collection('locations');

  CollectionReference<Map<String, dynamic>> get _usersRef => 
      _firestore.collection('users');

  Future<void> updateLocation(LocationModel location) async {
    await _locationsRef.doc(location.userId).set(
      location.toMap(),
      SetOptions(merge: true),
    );
  }

  Stream<LocationModel?> streamLocation(String userId) {
    return _locationsRef.doc(userId).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return LocationModel.fromMap(snapshot.data()!);
      }
      return null;
    });
  }

  Stream<List<LocationModel>> streamFamilyLocations(List<String> familyIds) {
    if (familyIds.isEmpty) return Stream.value([]);

    return _locationsRef
        .where('userId', whereIn: familyIds)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => LocationModel.fromMap(doc.data()))
            .toList());
  }

  Future<void> createUser(UserModel user) async {
    await _usersRef.doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<void> toggleLocationSharing(String userId, bool isSharing) async {
    await _usersRef.doc(userId).update({'isSharingLocation': isSharing});
  }
}