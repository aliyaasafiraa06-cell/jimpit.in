class ProfileModel {
  final String id;
  final String username;
  final String fullName;
  final String role;
  final String? wargaId;
  final bool isActive;

  const ProfileModel({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    this.wargaId,
    required this.isActive,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      wargaId: json['warga_id']?.toString(),
      isActive: json['is_active'] != false,
    );
  }
}
