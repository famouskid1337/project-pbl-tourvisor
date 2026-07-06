import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/services/auth_service.dart';

class ProfileModel {
  final int id;
  final String nama;
  final String email;
  final String? avatar;
  final String? avatarLocal;
  final String? tentang;

  ProfileModel({
    required this.id,
    required this.nama,
    required this.email,
    this.avatar,
    this.avatarLocal,
    this.tentang,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'],
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'],
      avatarLocal: json['avatar_local'],
      tentang: json['tentang'],
    );
  }

  String? get displayAvatar {
    if (avatarLocal != null && avatarLocal!.isNotEmpty) {
      // Kalau avatarLocal sudah full URL, pakai langsung
      if (avatarLocal!.startsWith('http')) return avatarLocal;
      // Kalau hanya path, tambah base URL
      return 'http://10.0.2.2:8000$avatarLocal';
    }
    if (avatar != null && avatar!.startsWith('http')) return avatar;
    return null;
  }
}

class ProfileState {
  final bool isLoading;
  final ProfileModel? profile;
  final String? error;

  const ProfileState({this.isLoading = false, this.profile, this.error});

  ProfileState copyWith({
    bool? isLoading,
    ProfileModel? profile,
    String? error,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      profile: profile ?? this.profile,
      error: error ?? this.error,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final _dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'));

  ProfileNotifier() : super(const ProfileState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final token = await AuthService.getToken();
      final response = await _dio.get(
        '/profile',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      state = state.copyWith(
        isLoading: false,
        profile: ProfileModel.fromJson(response.data['data']),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> update({
    required String nama,
    String? tentang,
    File? avatar,
  }) async {
    try {
      final token = await AuthService.getToken();
      final formData = FormData.fromMap({
        'nama': nama,
        if (tentang != null) 'tentang': tentang,
        if (avatar != null)
          'avatar': await MultipartFile.fromFile(
            avatar.path,
            filename: avatar.path.split('/').last,
          ),
      });

      final response = await _dio.post(
        '/profile/update',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      print('UPDATE RESPONSE: ${response.data}');

      if (response.data['success'] == true) {
        await fetch();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>(
  (ref) => ProfileNotifier(),
);
