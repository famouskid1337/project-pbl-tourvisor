class UserModel {
  final int id;
  final String nama;
  final String email;
  final String? avatar;
  final String? avatarLocal;
  final String? tentang;
  final String role;

  UserModel({
    required this.id,
    required this.nama,
    required this.email,
    this.avatar,
    this.avatarLocal,
    this.tentang,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      nama: json['nama'],
      email: json['email'],
      avatar: json['avatar'],
      avatarLocal: json['avatar_local'],
      tentang: json['tentang'],
      role: json['role'],
    );
  }
}
