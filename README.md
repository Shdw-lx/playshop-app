# PlayShop: Mobile Architecture

> Source of truth: *Cahier des charges maître* (2026-10-24) + complementary documents (final arbitrations, profiles & shops, enriched feed, spec n°5).
> Tags: **[DECISION]** = decided in the specs · **[PROPOSAL]** = suggested, needs validation · **[OPEN]** = not decided, do not invent.

---

## 1. Product frame

PlayShop is a social-commerce app: a vertical photo/video **Feed**, shop discovery, products, services and food, with purchase, booking and secure pick-up.

- **[DECISION]** The app opens **directly on the Feed**. No mandatory sign-up before browsing. Account creation is triggered only by a protected action (like, comment, save, buy, book), then the user returns to that action.
- **[DECISION]** One account, cumulative roles (Client, Creator, Influencer, Ambassador, Shop owner). Shops are separate commercial entities attached to the account, not second accounts.
- **[DECISION]** No delivery, transport or parcel tracking by PlayShop. Products are picked up in shop; services are performed by the merchant.
- **[DECISION]** Languages: French and English from v1. No hardcoded UI strings.
- **[DECISION]** The server is the source of truth for every financial state.
- **FIGMA LINK** https://www.figma.com/design/6XZ0hivsfacasdgrFIeR1x/PlayShop-design?node-id=2-2052&t=E6jaf1fBsoDo2MuP-0

## 2. Stack

| Concern | Choice | Status |
|---|---|---|
| Framework | Flutter / Dart (Android + iOS) | DECISION |
| Architecture | Feature-first, pragmatic Clean Architecture | DECISION |
| State | Riverpod | DECISION |
| Navigation | GoRouter (deep links, guards) | DECISION |
| HTTP | Dio (timeouts, secure interceptors) | DECISION |
| Backend | Django + DRF + PostgreSQL, Redis/Celery | PROPOSAL, not validated |
| Payments (PSP) | Per country | OPEN |

Because the backend is not validated, the app talks to the backend **only through repository interfaces** (see §5), so a mock or real implementation can be swapped without touching UI or domain code.

## 3. Folder structure

```
lib/
├── main_dev.dart / main_staging.dart / main_prod.dart
├── app/
│   ├── bootstrap.dart          # init, ProviderScope, error zones
│   ├── router/                 # GoRouter config, route names, guards
│   ├── theme/                  # tokens, ColorScheme, TextTheme, ThemeData (light/dark)
│   └── l10n/                   # ARB files: app_fr.arb, app_en.arb
├── core/
│   ├── network/                # Dio client, interceptors, idempotency, error mapping
│   ├── errors/                 # Failure types, error → message mapping
│   ├── security/               # secure token storage, session handling
│   ├── storage/                # local cache (display only), drafts of non-sensitive data
│   ├── config/                 # env/flavor config, feature flags
│   └── a11y/                   # reduced motion, contrast, touch-target helpers
├── shared/
│   ├── widgets/                # buttons, cards, sheets, badges, state views
│   └── utils/                  # formatters (money, date), validators
└── features/
    ├── auth/
    ├── feed/
    ├── shops/
    ├── catalog/
    ├── services/
    ├── orders/
    ├── bookings/
    ├── payments/
    ├── loyalty/
    ├── affiliates/
    ├── notifications/
    └── messaging/
        ├── presentation/       # pages, widgets, providers (Riverpod notifiers)
        ├── domain/             # entities, use cases (only when real logic exists)
        └── data/               # DTOs, remote data sources, repository implementations
```

Add features as the roadmap needs them; do not create empty folders ahead of time.

## 4. Layer rules

1. `presentation` depends on `domain`. `data` depends on `domain`. `domain` depends on nothing.
2. A feature never imports another feature's `data` or `presentation`. Cross-feature needs go through `domain` interfaces or `shared/`.
3. `domain/` is optional per feature. Simple CRUD screens may go presentation → repository directly. Add use cases only when there is business logic worth isolating.
4. DTOs never leak into the UI. Map DTO → entity in `data`.
5. Widgets contain no business or pricing logic.

## 5. Data access pattern

```
UI → Riverpod provider → Repository (interface in domain)
                              ├── RemoteRepository (Dio → API /v1)
                              └── MockRepository   (dev/tests, fake data)
```

- Providers expose `AsyncValue<T>`; every screen handles loading, empty, error and unavailable states explicitly.
- Switching mock/real is done via provider overrides per flavor.

## 6. Navigation and auth

- GoRouter with named routes and typed parameters. Deep links open the exact shop/offer when the app is installed.
- Initial route: `/feed`.
- **Intent replay [DECISION]:** when a guarded action is triggered by a visitor:
  1. store a `PendingIntent` (action type + target + params) in memory,
  2. push the auth flow, explaining why an account is needed,
  3. after successful auth, validate the intent is still valid, then replay it and return to the original context.
- Guards check **UX only**. Real authorization is always enforced server-side.
- Shop-scoped routes carry the `shopId`; a role in shop A never implies access to shop B.

## 7. Networking and security

- Versioned API (`/v1`), OpenAPI contracts, pagination and a standard error contract.
- Dio interceptors: auth token + refresh, locale header, request ID, retry with backoff for safe GETs only.
- **Idempotency-Key header on every critical POST** (payments, orders, refunds, extension payment).
- No PSP secret, API key, final price rule or financial state transition in the app.
- Tokens stored in secure storage. No secrets or sensitive data in logs.
- KYC documents, private contact data and balances are never cached in plain local storage or shown in public screens.
- Prices, discounts, stock and capacity shown in the app are display values; the server validates them again at checkout.

## 8. Money and state display

- Amounts are integers in minor units (or an exact decimal type), never `double`.
- Currency and market are always shown before confirmation.
- **A payment is "paid" in the UI only after server confirmation from the PSP.** A tapped button, a screenshot or a local state is never proof.
- Payment, order, refund, payout, dispute and booking states are modeled as separate enums.
- Every visible state has an explanation and a next action.

## 9. Feed engine

- Vertical `PageView` with one active player, limited preloading (next 1–2 items), adaptive quality, pause when off-screen, dispose players aggressively.
- Data-saver mode and autoplay control. Resume loading after interruption. Graceful handling of weak or unstable networks.
- Commercial posts link to the **official catalog item**; price and availability always come from the catalog, never from the post.
- Controls: "Why this post?", not interested, hide, report, reset recommendations (reset keeps follows, favorites and transaction history).
- Sponsored content is clearly labeled and separated from organic ranking.
- Ranking itself is server-side. The app only reports allowed interaction signals.
- Feed-specific metrics to instrument: time to first content, scroll smoothness, video start time, playback interruptions, load failure rate.

## 10. Theming and design system

- Centralized tokens: colors, spacing, radii, shadows, icon sizes, motion durations.
- Light, dark and auto (follows system, no flash on switch). Identity: sober premium charcoal/graphite with indigo/blue accents.
- Font: **Inter** for now. [OPEN] The arbitrations doc asks for a TikTok-like typeface, with the exact font and its license still to be validated.
- Motion references: press 80–140 ms, micro-icon 120–200 ms, panel 160–220 ms, screen transition 200–280 ms, post detail 220–320 ms, decorative max 450 ms. Respect reduced-motion.
- Never rely on color or emoji alone to express a status.

## 11. Internationalization

- ARB files `app_fr.arb` / `app_en.arb` with `flutter gen-l10n`.
- Locale-aware dates, times, currencies and phone prefixes.
- Optional FR/EN message translation in chat must preserve the original text ("See original").

## 12. Environments and flavors

`dev` · `staging` · `prod`, each with its own base URL, keys and feature flags. Pricing/market parameters come from the server (versioned, with effective date); never hardcode tariffs in the app.

## 13. Testing

- Unit tests for domain and mappers, widget tests for shared components and key screens, integration tests for critical flows.
- Blocking scenarios from the specs include: open directly on the Feed, browse without account, intent replay after auth, continuous feed loading, unstable network, duplicate/late payment events (server side), multi-shop cart with one failed payment, booking/no-show flow, single-use pick-up/validation code.
- Test on low-end Android and weak networks. Target: initial screens under 3 s on reference devices, 60 fps where hardware allows.

## 14. Business rules the app must respect (reference)

- Shop limit: 3 per account; a one-time 25,000 FCFA payment raises it to 5 total. A failed or unconfirmed payment never unlocks it.
- Shop badge: **5,000 FCFA for 8 months** (latest correction). Manual renewal, approval required, payment alone does not guarantee the badge.
- Multi-shop cart: one shared cart, **separate orders and payments per shop**; one failed shop payment does not cancel the others.
- Pick-up: QR + fallback code + shop second-step code. A scan or a code alone never finalizes; the client's final confirmation does.
- Bookings: 3 reschedules max per booking; no-show only after 15 min grace and an explicit shop declaration; penalty contest window 24 h.
- Rewards: 25 FCFA per eligible sale, 200 FCFA/week cap; not withdrawable or transferable; separate from wallet and influencer earnings.
- Ads: max 1 ad per 5 organic items; initial frequency cap 3 exposures per user per 7 days.
- Influencer/Ambassador commission programs are **postponed after V1**.
- LIVE shopping is **out of V1**.

## 15. Open points that block or shape code

| Topic | Impact |
|---|---|
| Backend and PSP choice per country | Real payments/wallet stay mocked until validated |
| Multi-order payment: single payment vs one per shop | Checkout flow design |
| Pick-up code duration, attempts, SMS fallback | Pick-up screens |
| Media limits (size, duration, formats, carousel count) | Studio and upload validation |
| Typeface | Theme setup |
| Regional price grids outside FCFA | Display of subscription prices |
| Rewards after refund (negative balance or not) | Ledger display; do not implement a negative balance |
| Geolocation scope and consent | Search and feed locality |

## 16. Suggested build order

1. **Foundations:** flavors, theme/tokens, l10n, router + intent replay guard, Dio client, error and state widgets.
2. **Feed + auth:** visitor feed, protected-action flow, login/sign-up.
3. **Shop block:** create shop, storefront, catalog (products/services/mixed).
4. **Commerce:** cart, orders, pick-up, bookings, payments (mocked until PSP).
5. **Social and growth:** messaging, notifications, loyalty, promotions.
6. **Later:** influencer/ambassador programs, advanced studio, ads.

> Note: the master spec says Shop block before Client block, while the arbitrations doc prioritizes Feed-first. Confirm the final order before step 2.