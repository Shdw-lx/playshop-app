import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/profile/domain/profile_repository.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Icône, nom et description de chaque statut.
extension ProfileRoleUi on ProfileRole {
  PsIconName get iconName => switch (this) {
    ProfileRole.client => PsIconName.marketBag,
    ProfileRole.creator => PsIconName.pen,
    ProfileRole.influencer => PsIconName.crown,
    ProfileRole.ambassador => PsIconName.gift,
    ProfileRole.owner => PsIconName.store,
  };

  String title(AppLocalizations l10n) => switch (this) {
    ProfileRole.client => l10n.statusClientTitle,
    ProfileRole.creator => l10n.statusCreatorTitle,
    ProfileRole.influencer => l10n.statusInfluencerTitle,
    ProfileRole.ambassador => l10n.statusAmbassadorTitle,
    ProfileRole.owner => l10n.statusOwnerTitle,
  };

  String description(AppLocalizations l10n) => switch (this) {
    ProfileRole.client => l10n.statusClientDesc,
    ProfileRole.creator => l10n.statusCreatorDesc,
    ProfileRole.influencer => l10n.statusInfluencerDesc,
    ProfileRole.ambassador => l10n.statusAmbassadorDesc,
    ProfileRole.owner => l10n.statusOwnerDesc,
  };
}
