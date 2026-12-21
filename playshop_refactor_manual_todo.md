# PlayShop Flutter: manual refactor TODO

Everything that scripts **can't** (or shouldn't) do. Scripts 1 to 3 already handled: stub screens, `_soon` / `_close` helpers, `PsColors` literals, auth split, placeholder pages, Screen→Page rename, shared widget promotion, lints and the audit report.

**Effort:** 🟢 under 1h · 🟡 half a day · 🔴 1+ day
**Rule for every item:** commit before, run `dart fix --apply && dart format lib && flutter analyze` after, commit again.

---

## 0. Right now (after the scripts)

- [ ] 🟢 Run `dart fix --apply && dart format lib && flutter analyze` and fix what is left. Most likely culprits:
    - [ ] Tear-offs rewritten to lambdas (`onTap: _close` → `() => closeOrGo(...)`) in a spot that expects a different callback type
    - [ ] Unused imports the fixer could not remove
    - [ ] New lint warnings from the rules the script added (`avoid_print`, `prefer_single_quotes`, `directives_ordering`, `always_use_package_imports`)
- [ ] 🟢 Smoke-test on a device or emulator: splash → welcome → feed → sign in → profile → edit profile → settings → sign out. The routes moved a lot, so check that every screen still opens.
- [ ] 🟢 Decide whether `tool/*.py` stays in the repo (useful history) or gets deleted. Keep `tool/audit_report.md` out of git or regenerate it regularly.

---

## 1. Stop `auth` depending on everything 🟡 (highest value)

`auth` imports 6 other features, only to wipe local data at sign-out.

- [ ] Create `core/security/session_cleanup.dart` with `sessionCleanupProvider` (throws `UnimplementedError` by default)
- [ ] Create `app/session_cleanup.dart` with `buildSessionCleanup(Ref)` holding the current cleanup code (shop drafts, profile store, interests, and the `invalidate` calls)
- [ ] Add `sessionCleanupProvider.overrideWith(buildSessionCleanup)` to the `ProviderScope` overrides in `app/bootstrap.dart`
- [ ] In `auth/data/sign_out_provider.dart`: delete the 6 `features/...` imports and make `_endSession` call `ref.read(sessionCleanupProvider)()` then `signOut()`
- [ ] **Check:** sign out, sign in with *another* account, confirm no data from the first account is visible (profile, feed, offers, shops, interests)
- [ ] Move `ProfileLocalStore` and `profileLocalStoreProvider` from `profile/data/profile_providers.dart` to `core/storage/profile_local_store.dart` (it only depends on `DisplayCache`). This removes `auth → profile/data` (3 imports).
- [ ] Re-run the audit: `auth` should import **nothing** from other features

---

## 2. Dio out of the domain and presentation layers 🔴

**Domain imports `dio`** (2 files): `catalog/domain/offer.dart`, `feed/domain/post.dart`. Both use `CancelToken` in repository method signatures.

- [ ] Design a small abstraction in `core/` (for example `CancelSignal` with `cancel()` and `isCancelled`) that the domain can use
- [ ] Implement it in the data layer as a wrapper around Dio's `CancelToken`
- [ ] Update the repository interfaces (offer, post), their Dio implementations, `media_repository` and `upload_queue` to use it
- [ ] **Check:** `grep -rn "package:dio" lib/features/*/domain` returns nothing

**Presentation imports `dio`** (5 files), probably to catch `DioException`:

- [ ] `messaging/presentation/open_conversation.dart`
- [ ] `settings/presentation/pages/security_page.dart`
- [ ] `shops/presentation/shop_errors.dart`
- [ ] `shops/presentation/widgets/storefront/shop_draft_card.dart`
- [ ] `sounds/presentation/sound_import_sheet.dart`

For each one: catch `DioException` in the repository, convert it with `mapDioException` (`core/network/error_mapper.dart`) into a `Failure`, and have the UI only handle `Failure` (the `FailureMessage` extension already maps those to l10n messages). Then `shop_errors.dart` and `offer_errors.dart` (now in `shared/utils/`) can probably be merged into one `Failure`-based mapper.

---

## 3. Break the feature cycles 🔴

The audit found 11 mutual dependencies:

```
catalog <-> feed        catalog <-> shops       catalog <-> favorites
catalog <-> messaging   auth <-> feed           auth <-> shops
auth <-> profile        profile <-> feed        profile <-> shops
profile <-> messaging   feed <-> favorites
```

- [ ] **Agree on a dependency order** and write it in `ARCHITECTURE.md`. Suggested starting point:
  `core → shared → leaves (auth, media, sounds, interests, permissions, onboarding) → profile, shops → catalog → feed → favorites, messaging, settings → app`
  (adjust it if shops genuinely needs to sit above catalog, which the audit suggests: `shops → catalog` has 8 domain imports)
- [ ] List every **upward** import under that order. This is your real to-do list. (Offered: a script that checks imports against the order; ask for it.)
- [ ] Fix upward imports with one of these, in this order of preference:
    1. Depend on an **id** (`shopId`, `offerId`) instead of the whole entity
    2. Move a **tiny shared value type** to `shared/domain/` (e.g. `ShopRef`, `OfferRef`, `PostRef`, `FavoriteRef`)
    3. **Invert** with an interface in the lower layer, implemented and injected from `app/` (same pattern as section 1)
- [ ] Watch the hub files, imported from everywhere: `catalog/domain/offer.dart` (14 imports), `catalog/data/offer_providers.dart` (10), `media/data/media_repository.dart` (9), `shops/data/shop_providers.dart` (8), `profile/data/profile_providers.dart` (7), `feed/data/feed_providers.dart` (6), `feed/domain/post.dart` (6)

### Widgets still imported across features (script couldn't move them)

They need providers or entities, so each needs a decision:

- [ ] `favorites/.../favorite_actions.dart` (used by catalog, feed, shops)
- [ ] `favorites/.../share_sheet.dart` (used by feed)
- [ ] `messaging/presentation/open_conversation.dart` (used by catalog, profile, shops)
- [ ] `shops/presentation/open_my_shops.dart` (used by profile)
- [ ] `shops/.../shop_logo.dart` (used by catalog)
- [ ] `sounds/presentation/sound_sheet.dart` (used by feed)
- [ ] `profile/.../profile_post_tile.dart` (used by shops)
- [ ] `catalog/.../offer_kind_picker.dart` (used by shops)
- [ ] `feed/.../immersive_pager.dart` (used by favorites)

Options per file: make it take plain parameters and callbacks (then it can go to `shared/`), keep it as the owning feature's public widget and accept the dependency (only if the direction is *downward*), or turn navigation helpers like `open_*` into router-level functions in `app/`.

### Cross-feature pages imported by `settings`

- [ ] `settings` imports `profile` pages (`edit_profile_page`, `statuses_page`), `favorites_page`, `interests_page`. Check whether it only needs the route path; if so, use `AppRoutes` constants and `context.push` instead of importing the page.

---

## 4. Move form logic out of widgets into Riverpod notifiers 🔴

Validation, saving, error mapping and `setState` currently live inside `State` classes. Target pattern (from your architecture doc): `presentation → notifier → repository`.

Likely candidates (confirm by size and `setState` count):

- [ ] `feed/.../create_post_page.dart`
- [ ] `shops/.../edit_shop_page.dart`
- [ ] `shops/.../create_shop_page.dart`
- [ ] `profile/.../edit_profile_page.dart`
- [ ] `auth/.../sign_in_page.dart`, `sign_up_page.dart`, `forgot_password_page.dart` (they share the same "loading / error / submit" shape, so one small shared notifier pattern may cover all three)

For each: define a state class (loading, error, field errors), a notifier with `submit()`, widgets that only `ref.watch` and render, and a unit test for the notifier. Do **one screen first** and reuse the pattern.

---

## 5. Design tokens 🟡

Done by script: 263 repeated colors → `PsColors`. Left to do:

- [ ] **Decide the spacing scale.** `PsSpacing` is 4 / 8 / 12 / 16 / 24 / 32, but the code uses 6, 10, 14, 18, 20, 22…. Either extend the scale to fit real usage, or round the odd values to the scale (this changes the visual slightly, so check the design).
- [ ] Replace `SizedBox` / `EdgeInsets` numeric literals with `PsSpacing.*` once the scale is decided
- [ ] **Text styles.** Create `PsText` (or put styles in `TextTheme`) for the real recurring styles; most of the 300+ inline `TextStyle(` are unique, so group them by role (title, body, caption, button) rather than by exact match
- [ ] Move the colors that should change with light/dark from `PsColors` (raw, theme-agnostic) into `PsPalette`, then use `context.ps.*`
- [ ] Remaining `Colors.white` (about 230 uses) and one-off `Color(0x…)` literals not covered by `PsColors`
- [ ] Confirm the font question from the specs: Inter is in use, the arbitration document asks for a TikTok-like typeface (license check still open)

---

## 6. Leftovers from the Screen→Page rename 🟢

The script skipped two names that clash:

- [ ] `FeedScreen` → `FeedPage`: clashes with the domain class `FeedPage` in `feed/domain/post.dart`. Rename the domain class first (e.g. `FeedBatch`), then re-run `python3 tool/refactor_steps_4.py --only=rename`.
- [ ] `OfferScreen` → `OfferPage`: clashes with the `OfferPage` widget in `catalog/presentation/widgets/offer/`. Rename that widget (e.g. `OfferView`) and its file, then re-run the same command.

---

## 7. Dev-only code and decisions 🟢

- [ ] **Fake repositories:** `FakeAuthRepository`, `LocalProfileRepository` and the `kUseFakeApi` flag are still there unless you ran `--remove-fakes`. Your architecture doc says "no mock data in `lib/`". Decide: remove, or move behind a clearly dev-only flavor.
- [ ] Dev button in `auth_page.dart` (`signInDevButton`) and any `dev-token` usage: make sure none of it can ship in prod
- [ ] The ~16 `TODO` comments: turn each into a ticket or delete it
- [ ] `HOLD_SPLASH` and similar `dart-define` dev switches: confirm they are ignored in prod (the splash already checks `isProd`)

---

## 8. Conventions to settle 🟢

- [ ] **Where Riverpod providers live.** Today `*_providers.dart` sit in `data/`, while your doc puts providers in `presentation/`. Pick one, document it, and keep the audit tweak that ignores `*_providers.dart` imports.
- [ ] **Public API per feature.** If you accept some cross-feature imports, decide which files are "public" (e.g. a `features/x/x.dart` barrel or an `api/` folder) and treat any other import across features as a violation.
- [ ] **Naming:** `Page` = routed screen, widgets in `widgets/`. Add it to `ARCHITECTURE.md` so new code follows it.
- [ ] Empty feature scaffolds (`affiliates`, `bookings`, `loyalty`, `notifications`, `orders`, `payments`, `services`): keep the 19-line placeholder pages (the router uses them) but make sure they are not reachable in prod builds until built

---

## 9. Code size and duplication 🟡

- [ ] Split the largest widget files (250 to 480 lines): `onboarding_widgets.dart`, `sound_sheet.dart`, `auth_widgets.dart` (one widget per file, or at least per concern)
- [ ] **Animations:** about 14 files create their own `AnimationController`. Extract the common pattern (looping ambient animation, respect `reduceMotion`) into `shared/` (a mixin or a small widget).
- [ ] **Bottom sheets:** 14 files call `showModalBottomSheet` with their own styling. Create one `showPsSheet(...)` helper (shape, handle, background from tokens).
- [ ] **Hardcoded UI strings:** run `grep -rn "Text('" lib` and move user-facing strings to the ARB files (FR + EN). Your rule is "no hardcoded UI strings".

---

## 10. Guardrails so it doesn't get messy again 🟡

- [ ] **Layer check in CI.** Script (or `import_lint` / `custom_lint`) that fails when `domain` imports `data`, `presentation` or `dio`, or when a feature imports an *upward* feature (see section 3).
- [ ] `flutter analyze` and `dart format --set-exit-if-changed` as required CI steps
- [ ] **Tests.** Only `idempotency_test` and `money_test` exist. Add, at least: a notifier test per migrated form (section 4), a repository mapper test (`mapDioException` → `Failure`), and the **sign-out cleanup test** from section 1 (nothing from the previous user survives).
- [ ] Pull request template with a short checklist: no hardcoded colors/strings, no cross-feature imports without justification, new state in a notifier

---

## Suggested order

1. Section 0 (verify the scripts' output)
2. Section 1 (auth decoupling): fast, big payoff
3. Section 6 (rename leftovers): quick and tidy
4. Section 2 (Dio out of domain/presentation)
5. Section 3 (cycles), together with the layer check from section 10
6. Section 4 (notifiers), one screen at a time, in parallel with feature work
7. Sections 5, 7, 8, 9 as steady background cleanup