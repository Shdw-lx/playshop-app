import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/network/error_mapper.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';

class RemoteProfileRepository implements ProfileRepository {
  RemoteProfileRepository(this._dio);
  final Dio _dio;

  @override
  Future<UserProfile> me() => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.me);
    return _fromJson(res.data!);
  });

  // No posts module on the backend yet: genuinely empty, nothing invented.
  @override
  Future<List<ProfilePost>> myPosts() async => const [];

  @override
  Future<UserProfile> updateMe(ProfileUpdate u) => _guard(() async {
    var res = await _dio.put<Map<String, dynamic>>(
      ApiEndpoints.me,
      data: {
        'publicName': u.displayName.trim(),
        'username': u.handle.trim(), // @NotBlank server-side
        'bio': u.bio.trim(),
        'country': u.country.trim(),
      },
    );
    if (u.avatarBytes != null) {
      res = await _upload(ApiEndpoints.meAvatar, u.avatarBytes!, 'avatar');
    }
    if (u.bannerBytes != null) {
      res = await _upload(ApiEndpoints.meCover, u.bannerBytes!, 'cover');
    }
    return _fromJson(res.data!);
  });

  Future<Response<Map<String, dynamic>>> _upload(
      String path,
      Uint8List bytes,
      String name,
      ) {
    final (ext, mime) = _sniff(bytes);
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: '$name.$ext',
        contentType: DioMediaType.parse(mime), // Dio >= 5.8
      ),
    });
    return _dio.post<Map<String, dynamic>>(path, data: form);
  }

  (String, String) _sniff(Uint8List b) {
    if (b.length > 3 && b[0] == 0x89 && b[1] == 0x50) return ('png', 'image/png');
    if (b.length > 11 && b[0] == 0x52 && b[1] == 0x49 && b[8] == 0x57 && b[9] == 0x45) {
      return ('webp', 'image/webp');
    }
    return ('jpg', 'image/jpeg');
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  UserProfile _fromJson(Map<String, dynamic> j) {
    final stats = (j['stats'] as Map?)?.cast<String, dynamic>() ?? const {};
    return UserProfile(
      id: j['id'] as String,
      displayName: _nonEmpty(j['publicName']) ?? '',
      handle: _nonEmpty(j['username']),
      country: _nonEmpty(j['country']),
      bio: _nonEmpty(j['bio']),
      postCount: (stats['posts'] as num?)?.toInt() ?? 0,
      followerCount: (stats['followers'] as num?)?.toInt() ?? 0,
      followingCount: (stats['following'] as num?)?.toInt() ?? 0,
      roles: _roles(j['roles']),
      // TODO: remove the fallback once the backend sends memberSince.
      memberSince:
      DateTime.tryParse((j['memberSince'] as String?) ?? '') ?? DateTime.now(),
      avatarUrl: _abs(j['avatarUrl']),
      bannerUrl: _abs(j['coverUrl']),
    );
  }

  String? _abs(Object? v) {
    final s = _nonEmpty(v);
    if (s == null) return null;
    if (s.startsWith('http')) return s;
    return Uri.parse(_dio.options.baseUrl).resolve(s).toString();
  }

  Set<ProfileRole> _roles(Object? raw) {
    final out = <ProfileRole>{ProfileRole.client}; // every account is a Client
    if (raw is List) {
      for (final r in raw) {
        switch (r.toString().toLowerCase()) {
          case 'creator': out.add(ProfileRole.creator);
          case 'influencer': out.add(ProfileRole.influencer);
          case 'ambassador': out.add(ProfileRole.ambassador);
          case 'owner' || 'shop_owner': out.add(ProfileRole.owner);
        }
      }
    }
    return out;
  }

  String? _nonEmpty(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
      (ref) => RemoteProfileRepository(ref.watch(dioProvider)),
);

// Depend on the session: sign-out => data dropped, sign-in => loads /profiles/me.
final myProfileProvider = FutureProvider.autoDispose<UserProfile>((ref) {
  ref.watch(sessionControllerProvider);
  return ref.watch(profileRepositoryProvider).me();
});

final myPostsProvider = FutureProvider.autoDispose<List<ProfilePost>>((ref) {
  ref.watch(sessionControllerProvider);
  return ref.watch(profileRepositoryProvider).myPosts();
});