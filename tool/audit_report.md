# PlayShop - architecture audit

## Cross-feature imports (feature -> feature/layer)

| from | to | layer | files |
|---|---|---|---|
| shops | catalog | domain | 8 |
| feed | media | data | 6 |
| feed | catalog | domain | 5 |
| catalog | shops | data | 4 |
| shops | catalog | data | 4 |
| auth | profile | data | 3 |
| favorites | feed | domain | 3 |
| feed | profile | data | 3 |
| messaging | feed | presentation (presentation!) | 3 |
| profile | auth | presentation (presentation!) | 3 |
| shops | auth | presentation (presentation!) | 3 |
| catalog | feed | data | 2 |
| catalog | media | data | 2 |
| catalog | shops | domain | 2 |
| favorites | catalog | data | 2 |
| favorites | feed | presentation (presentation!) | 2 |
| feed | auth | presentation (presentation!) | 2 |
| feed | catalog | data | 2 |
| feed | favorites | domain | 2 |
| feed | favorites | presentation (presentation!) | 2 |
| feed | sounds | data | 2 |
| feed | sounds | presentation (presentation!) | 2 |
| interests | shops | data | 2 |
| interests | shops | domain | 2 |
| profile | feed | data | 2 |
| profile | feed | domain | 2 |
| profile | shops | presentation (presentation!) | 2 |
| auth | catalog | data | 1 |
| auth | feed | data | 1 |
| auth | interests | data | 1 |
| auth | shops | data | 1 |
| catalog | favorites | data | 1 |
| catalog | favorites | domain | 1 |
| catalog | favorites | presentation (presentation!) | 1 |
| catalog | feed | domain | 1 |
| catalog | messaging | domain | 1 |
| catalog | messaging | presentation (presentation!) | 1 |
| catalog | shops | presentation (presentation!) | 1 |
| favorites | auth | presentation (presentation!) | 1 |
| favorites | feed | data | 1 |
| feed | catalog | presentation (presentation!) | 1 |
| feed | favorites | data | 1 |
| feed | sounds | domain | 1 |
| interests | catalog | domain | 1 |
| messaging | auth | presentation (presentation!) | 1 |
| messaging | catalog | data | 1 |
| messaging | media | data | 1 |
| messaging | profile | data | 1 |
| onboarding | auth | presentation (presentation!) | 1 |
| profile | auth | data | 1 |
| profile | messaging | domain | 1 |
| profile | messaging | presentation (presentation!) | 1 |
| profile | shops | data | 1 |
| settings | auth | data | 1 |
| settings | favorites | presentation (presentation!) | 1 |
| settings | interests | presentation (presentation!) | 1 |
| settings | profile | presentation (presentation!) | 1 |
| shops | catalog | presentation (presentation!) | 1 |
| shops | favorites | data | 1 |
| shops | favorites | domain | 1 |
| shops | favorites | presentation (presentation!) | 1 |
| shops | feed | data | 1 |
| shops | messaging | domain | 1 |
| shops | messaging | presentation (presentation!) | 1 |
| shops | profile | presentation (presentation!) | 1 |

## Layer violations

### presentation imports its own data layer directly (55)

- `features/auth/presentation/pages/forgot_password_page.dart`
- `features/auth/presentation/pages/sign_in_page.dart`
- `features/auth/presentation/pages/sign_up_page.dart`
- `features/catalog/presentation/pages/my_offers_page.dart`
- `features/catalog/presentation/widgets/offer/offer_page.dart`
- `features/favorites/presentation/pages/collection_page.dart`
- `features/favorites/presentation/pages/favorite_posts_viewer_page.dart`
- `features/favorites/presentation/pages/favorites_page.dart`
- `features/favorites/presentation/widgets/collection_dialogs.dart`
- `features/favorites/presentation/widgets/favorite_actions.dart`
- `features/favorites/presentation/widgets/favorite_grid.dart`
- `features/favorites/presentation/widgets/share_sheet.dart`
- `features/feed/presentation/pages/create_post_page.dart`
- `features/feed/presentation/pages/feed_viewer_page.dart`
- `features/feed/presentation/pages/post_detail_page.dart`
- `features/feed/presentation/pages/posts_viewer_page.dart`
- `features/feed/presentation/widgets/feed/comment_composer.dart`
- `features/feed/presentation/widgets/feed/comments_panel.dart`
- `features/feed/presentation/widgets/feed/feed_grid_view.dart`
- `features/feed/presentation/widgets/feed/feed_split_view.dart`
- `features/feed/presentation/widgets/feed/post_card.dart`
- `features/feed/presentation/widgets/upload/upload_banner.dart`
- `features/feed/presentation/widgets/upload/upload_queue_sheet.dart`
- `features/interests/presentation/pages/interests_page.dart`
- `features/messaging/presentation/open_conversation.dart`
- `features/messaging/presentation/pages/conversation_page.dart`
- `features/messaging/presentation/pages/messaging_page.dart`
- `features/messaging/presentation/widgets/conversation_actions_sheet.dart`
- `features/messaging/presentation/widgets/conversation_filters.dart`
- `features/messaging/presentation/widgets/conversation_list_pane.dart`
- `features/messaging/presentation/widgets/conversation_search_field.dart`
- `features/messaging/presentation/widgets/conversation_view.dart`
- `features/onboarding/presentation/pages/splash_page.dart`
- `features/onboarding/presentation/pages/welcome_page.dart`
- `features/permissions/presentation/pages/permissions_page.dart`
- `features/profile/presentation/pages/edit_profile_page.dart`
- `features/profile/presentation/pages/profile_page.dart`
- `features/profile/presentation/pages/public_profile_page.dart`
- `features/profile/presentation/pages/statuses_page.dart`
- `features/profile/presentation/widgets/profile_edit_form.dart`
- `features/profile/presentation/widgets/profile_handle_status.dart`
- `features/shops/presentation/open_my_shops.dart`
- `features/shops/presentation/pages/create_shop_page.dart`
- `features/shops/presentation/pages/edit_shop_page.dart`
- `features/shops/presentation/pages/my_shops_page.dart`
- `features/shops/presentation/pages/shop_page.dart`
- `features/shops/presentation/widgets/create/shop_category_picker.dart`
- `features/shops/presentation/widgets/discover/discover_filter_sheet.dart`
- `features/shops/presentation/widgets/discover/discover_filters.dart`
- `features/shops/presentation/widgets/discover/discover_results.dart`
- `features/shops/presentation/widgets/discover/discover_search_field.dart`
- `features/shops/presentation/widgets/shop_logo.dart`
- `features/shops/presentation/widgets/storefront/shop_draft_card.dart`
- `features/sounds/presentation/sound_import_sheet.dart`
- `features/sounds/presentation/sound_sheet.dart`

### domain imports dio (2)

- `features/catalog/domain/offer.dart`
- `features/feed/domain/post.dart`

### presentation imports dio (5)

- `features/messaging/presentation/open_conversation.dart`
- `features/settings/presentation/pages/security_page.dart`
- `features/shops/presentation/shop_errors.dart`
- `features/shops/presentation/widgets/storefront/shop_draft_card.dart`
- `features/sounds/presentation/sound_import_sheet.dart`

