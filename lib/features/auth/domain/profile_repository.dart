enum ProfileRole { client, creator, influencer, ambassador, owner }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.postCount,
    required this.followerCount,
    required this.followingCount,
    required this.roles,
    required this.memberSince,
    this.handle,
    this.country,
    this.bio,
    this.avatarUrl,
    this.bannerUrl,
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
  final DateTime memberSince;
  final String? avatarUrl;
  final String? bannerUrl;
}

/// Champs modifiables. Une chaîne vide = champ effacé.
class ProfileUpdate {
  const ProfileUpdate({
    required this.displayName,
    this.handle = '',
    this.bio = '',
    this.country = '',
  });

  final String displayName;
  final String handle;
  final String bio;
  final String country;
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
  Future<List<ProfilePost>> myPosts();
  Future<UserProfile> updateMe(ProfileUpdate update);
}
