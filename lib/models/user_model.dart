class UserModel {
  final String uid;
  final String email;
  final String? phoneNumber;
  final String displayName;
  final String? photoURL;
  final bool isSharingLocation;
  final DateTime createdAt;
  final List<String> familyGroupIds;

  UserModel({
    required this.uid,
    required this.email,
    this.phoneNumber,
    required this.displayName,
    this.photoURL,
    this.isSharingLocation = true,
    required this.createdAt,
    this.familyGroupIds = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'photoURL': photoURL,
      'isSharingLocation': isSharingLocation,
      'createdAt': createdAt.toIso8601String(),
      'familyGroupIds': familyGroupIds,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'],
      displayName: map['displayName'] ?? 'Anonymous',
      photoURL: map['photoURL'],
      isSharingLocation: map['isSharingLocation'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
      familyGroupIds: List<String>.from(map['familyGroupIds'] ?? []),
    );
  }
}