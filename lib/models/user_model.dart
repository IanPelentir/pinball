/// Modelo de usuário simplificado.
class UserModel {
  final String uid;
  final String email;
  final String displayName;

  const UserModel({
    required this.uid,
    required this.email,
    this.displayName = 'Jogador',
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String? ?? 'Jogador',
    );
  }

  Map<String, dynamic> toMap() => {
    'email': email,
    'displayName': displayName,
  };
}
