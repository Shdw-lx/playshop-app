import 'dart:typed_data';

enum ProfileRole { client, creator, influencer, ambassador, owner }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.postCount,
    required this.followerCount,
    required this.followingCount,
    required this.roles,
    this.memberSince,
    this.handle,
    this.country,
    this.bio,
    this.avatarUrl,
    this.bannerUrl,
    this.avatarBytes,
    this.bannerBytes,
  });

  final String id;

  /// Peut être vide tant que l'utilisateur ne l'a pas renseigné.
  final String displayName;
  final String? handle; // sans le « @ »
  final String? country;
  final String? bio;
  final int postCount;
  final int followerCount;
  final int followingCount;
  final Set<ProfileRole> roles;
  final DateTime? memberSince;
  final String? avatarUrl;
  final String? bannerUrl;
  final Uint8List? avatarBytes;
  final Uint8List? bannerBytes;
}

/// Champs modifiables. Une chaîne vide = champ effacé.
/// Champs modifiables. Une chaîne vide = champ effacé.
class ProfileUpdate {
  const ProfileUpdate({
    required this.displayName,
    this.handle = '',
    this.bio = '',
    this.country = '',
    this.avatarBytes,
    this.bannerBytes,
  });

  final String displayName;
  final String handle;
  final String bio;
  final String country;

  /// Nouvelles images choisies sur l'appareil. null = inchangée.
  final Uint8List? avatarBytes;
  final Uint8List? bannerBytes;
}

class ProfilePost {
  const ProfilePost({required this.id, required this.views, this.thumbUrl});
  final String id;
  final int views;
  final String? thumbUrl;
}

/// Contrat de la feature « profil ». Le serveur reste seul juge des droits
/// et de l'unicité de l'identifiant.
abstract interface class ProfileRepository {
  Future<UserProfile> me();

  /// Profil public d'un autre utilisateur ; null s'il n'existe pas.
  Future<UserProfile?> byUsername(String username);
  Future<UserProfile> updateMe(ProfileUpdate update);
  Future<UsernameStatus> checkUsername(String username);
}

/// Réponse du serveur à « ce pseudo est-il libre ? ».
enum UsernameStatus { available, taken, reserved, invalid }

enum ProfileErrorCode {
  usernameTaken,
  usernameReserved,
  usernameInvalid,
  network,
  unknown,
}

class ProfileException implements Exception {
  const ProfileException(this.code);
  final ProfileErrorCode code;

  @override
  String toString() => 'ProfileException(${code.name})';
}
