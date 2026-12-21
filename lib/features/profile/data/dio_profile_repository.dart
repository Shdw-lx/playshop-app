import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/features/profile/domain/profile_repository.dart';

/// Implémentation RÉELLE : /profiles/me. Les rôles viennent de /auth/me.
class DioProfileRepository implements ProfileRepository {
  DioProfileRepository(this._dio);
  final Dio _dio;

  static const _networkErrors = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };
  static const _roleByName = {
    'CLIENT': ProfileRole.client,
    'CREATOR': ProfileRole.creator,
    'INFLUENCER': ProfileRole.influencer,
    'AMBASSADOR': ProfileRole.ambassador,
  };

  @override
  Future<UserProfile> me() async {
    try {
      final res = await Future.wait([
        _dio.get<Map<String, dynamic>>(ApiEndpoints.profileMe),
        _dio.get<Map<String, dynamic>>(ApiEndpoints.authMe),
      ]);
      return _toProfile(res[0].data ?? const {}, res[1].data ?? const {});
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<UserProfile?> byUsername(String username) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.profileByUsername(username),
      );
      final data = res.data;
      return data == null ? null : _toProfile(data, const {});
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw _toException(e);
    }
  }

  @override
  Future<UsernameStatus> checkUsername(String username) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.usernameAvailable,
        queryParameters: {'username': username},
      );
      final data = res.data ?? const {};
      if (data['available'] == true) return UsernameStatus.available;
      final reason = '${data['reason']}'.toUpperCase();
      if (reason.contains('RESERVED')) return UsernameStatus.reserved;
      if (reason.contains('INVALID')) return UsernameStatus.invalid;
      return UsernameStatus.taken;
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  @override
  Future<UserProfile> updateMe(ProfileUpdate u) async {
    try {
      await _dio.put<Map<String, dynamic>>(
        ApiEndpoints.profileMe,
        data: {
          'publicName': u.displayName.trim(),
          'username': u.handle.trim(),
          'bio': u.bio.trim(),
          'country': u.country.trim(),
        },
      );
      if (u.avatarBytes != null) {
        await _upload(ApiEndpoints.profileAvatar, u.avatarBytes!);
      }
      if (u.bannerBytes != null) {
        await _upload(ApiEndpoints.profileCover, u.bannerBytes!);
      }
    } on DioException catch (e) {
      throw _toException(e);
    }
    return me();
  }

  Future<void> _upload(String path, Uint8List bytes) {
    final png = bytes.length > 3 && bytes[0] == 0x89 && bytes[1] == 0x50;
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: png ? 'image.png' : 'image.jpg',
        contentType: DioMediaType('image', png ? 'png' : 'jpeg'),
      ),
    });
    return _dio.post<void>(path, data: form);
  }

  UserProfile _toProfile(Map<String, dynamic> p, Map<String, dynamic> u) {
    final stats = p['stats'] is Map ? p['stats'] as Map : const {};
    return UserProfile(
      id: _str(u['id']) ?? _str(p['id']) ?? '',
      displayName: _str(p['publicName']) ?? _str(u['fullName']) ?? '',
      handle: _str(p['username']),
      country: _str(p['country']),
      bio: _str(p['bio']),
      postCount: _int(stats['posts']),
      followerCount: _int(stats['followers']),
      followingCount: _int(stats['following']),
      roles: _roles(u['roles']),
      avatarUrl: _url(p['avatarUrl']),
      bannerUrl: _url(p['coverUrl']),
    );
  }

  Set<ProfileRole> _roles(Object? raw) {
    final out = <ProfileRole>{ProfileRole.client};
    if (raw is List) {
      for (final name in raw) {
        final role = _roleByName[name];
        if (role != null) out.add(role);
      }
    }
    return out;
  }

  /// Le serveur peut renvoyer un chemin relatif (/media/...).
  String? _url(Object? value) {
    final s = _str(value);
    if (s == null) return null;
    if (s.startsWith('http')) return s;
    final origin = Uri.parse(_dio.options.baseUrl).origin;
    return '$origin${s.startsWith('/') ? '' : '/'}$s';
  }

  String? _str(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  int _int(Object? v) => v is num ? v.toInt() : 0;

  ProfileException _toException(DioException e) {
    if (_networkErrors.contains(e.type)) {
      return const ProfileException(ProfileErrorCode.network);
    }
    final data = e.response?.data;
    final code = data is Map ? '${data['code']}'.toUpperCase() : '';
    if (code.contains('USERNAME_RESERVED')) {
      return const ProfileException(ProfileErrorCode.usernameReserved);
    }
    if (code.contains('USERNAME_INVALID')) {
      return const ProfileException(ProfileErrorCode.usernameInvalid);
    }
    if (e.response?.statusCode == 409 || code.contains('USERNAME')) {
      return const ProfileException(ProfileErrorCode.usernameTaken);
    }
    return const ProfileException(ProfileErrorCode.unknown);
  }
}
