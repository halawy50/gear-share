import 'package:cloud_firestore/cloud_firestore.dart';

class ModelPerson {
  final String personId;
  final String name;
  final String phoneNumber;
  final String whatsUp;
  final String email;
  final String photo;
  final String city;
  final bool status;
  final Timestamp createdAt;

  ModelPerson({
    required this.personId,
    required this.name,
    required this.phoneNumber,
    required this.whatsUp,
    required this.email,
    required this.photo,
    required this.city,
    required this.status,
    required this.createdAt,
  });

  factory ModelPerson.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ModelPerson(
      personId: doc.id,
      name: data['name'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      whatsUp: data['whatsUp'] ?? '',
      email: data['email'] ?? '',
      photo: data['photo'] ?? '',
      city: data['city'] ?? '',
      status: data['status'] ?? true,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  /// 🔁 دالة للنسخ مع التعديل
  ModelPerson copyWith({
    String? name,
    String? phoneNumber,
    String? whatsUp,
    String? email,
    String? photo,
    String? city,
    bool? status,
    Timestamp? createdAt,
  }) {
    return ModelPerson(
      personId: personId, // لا يتغير
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsUp: whatsUp ?? this.whatsUp,
      email: email ?? this.email,
      photo: photo ?? this.photo,
      city: city ?? this.city,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
