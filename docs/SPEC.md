# brewclub — Coffee Subscription Platform. Technical Spec (source of truth)

Monorepo layout:

```
coffee/
  backend/        # Spring Boot 3.x, Java 21, Maven, PostgreSQL
  customer_app/   # Flutter — customer app (project name: brewclub)
  barista_app/    # Flutter — barista/staff app (project name: brewclub_barista)
  docs/           # this spec + design tokens
```

Product: city coffee subscription. Customer buys a plan (22–23 coffees/month, max 2/day,
workdays only), shows a rotating one-time QR; barista scans it with the staff app; backend
validates entitlement and records redemption. Barista chooses the drink (menu item) at confirm
time. Cafes manage their own menu positions via the barista app (owner role).

Languages: **ru** (Russian, default) and **kk** (Kazakh). The user's locale is stored in DB
(`users.locale`, `baristas.locale`) and also sent as `Accept-Language` header. All localized
content entities store both `name_ru`/`name_kk` (and desc) columns; API returns BOTH raw fields
and a resolved `name` for the request locale.

---

## 1. Backend

- Spring Boot 3.4.x, Java 21, Maven (`pom.xml`, include `.mvn` wrapper not required — built in Docker).
- Base package: `kz.brewclub.api`. Context path: `/api/v1`.
- PostgreSQL 16. Dev: `spring.jpa.hibernate.ddl-auto=update` + `DataSeeder` (CommandLineRunner)
  seeding cities, plans, demo cafes with hours/menu, demo barista. Seeder is idempotent (checks count).
- Auth: JWT (HMAC-SHA256, `jjwt` or `spring-security-oauth2-jose` — pick one, keep simple).
  Access token 30 min, refresh token 30 days stored in `refresh_tokens` table (rotated on refresh).
  Two principal types: CUSTOMER (users) and BARISTA (baristas) — encode `role` claim; separate
  security filter chains or role checks on `/barista/**`.
- OTP login via WhatsApp: `WhatsAppSender` interface (`send(phone, message)`), implementations:
  `LoggingWhatsAppSender` (dev, default: logs the code and returns it in response `devCode` field
  when `app.otp.expose-dev-code=true`) and `GreenApiWhatsAppSender` stub (config keys
  `app.whatsapp.green-api.id/token`, calls Green API sendMessage endpoint via RestClient; enabled
  by profile/property). OTP: 4 digits, TTL 5 min, max 5 attempts, resend cooldown 45 s, stored in
  `otp_requests` (phone, code_hash, expires_at, attempts, verified).
- Rate limiting is out of scope for MVP (leave TODO), but OTP resend cooldown is enforced.
- Errors: RFC-7807-ish JSON `{ "code": "SUBSCRIPTION_EXPIRED", "message": "<localized>", "status": 409 }`.
  Message localized via `messages_ru.properties` / `messages_kk.properties` using request locale.
- OpenAPI via springdoc (`/api/v1/swagger-ui.html`).
- CORS: allow all in dev.
- Timezone: `Asia/Almaty` for all business-day/daily-limit calculations.

### 1.1 Data model (tables)

- `users`: id (uuid), phone (unique, E.164 `+7...`), name, gender (`MALE|FEMALE`), city_id FK,
  locale (`ru|kk`), avatar_url, created_at, deleted_at (soft delete).
- `cities`: id, name_ru, name_kk, lat, lon, is_active. Seed: Алматы/Алматы, Астана/Астана,
  Шымкент/Шымкент, Атырау/Атырау, Актобе/Ақтөбе, Тараз/Тараз, Семей/Семей, Павлодар/Павлодар,
  Костанай/Қостанай, Усть-Каменогорск/Өскемен (kk names correct: Алматы, Астана, Шымкент, Атырау,
  Ақтөбе, Тараз, Семей, Павлодар, Қостанай, Өскемен).
- `cafes`: id, city_id FK, name, description_ru, description_kk, address_ru, address_kk, lat, lon,
  phone, photo_url, is_active. Rating fields denormalized: rating_avg, rating_count.
- `cafe_hours`: cafe_id, day_of_week (1–7 ISO), opens_at (time), closes_at (time), is_closed.
- `cafe_tags`: cafe_id, tag_ru, tag_kk (element collection is fine).
- `menu_items`: id, cafe_id FK, name_ru, name_kk, category (`COFFEE|TEA|OTHER`), volume_ml (nullable),
  is_available, sort_order, included_in_subscription (bool, default true). No prices for MVP
  (subscription covers it) — but add `extra_charge` (int, tenge, default 0) for premium drinks.
- `plans`: id (string: `base|plus|max`), name, coffees_per_month, price_kzt, badge_ru/badge_kk
  (nullable), color_hex, is_active, sort_order. Seed: base/22/14900/#D47C3A, plus/23/18900/
  «Популярный»-«Танымал»/#7A9E7E, max/23/24900/«VIP»/#C4756A.
- `subscriptions`: id, user_id FK, plan_id FK, status (`PENDING_PAYMENT|ACTIVE|EXPIRED|CANCELLED`),
  period_start (date), period_end (date), coffees_total, coffees_used, auto_renew (bool),
  created_at. One ACTIVE per user max.
- `payments`: id, user_id, subscription_id, provider (`MOCK|KASPI`), provider_payment_id,
  amount_kzt, status (`CREATED|SUCCEEDED|FAILED|REFUNDED`), checkout_url, created_at, paid_at.
- `redemptions`: id, subscription_id FK, user_id, cafe_id, barista_id, menu_item_id (nullable until
  confirm), status (`PENDING|CONFIRMED|CANCELLED|EXPIRED`), qr_jti (unique — enforces one-time QR),
  created_at, confirmed_at. PENDING expires after 2 min (checked lazily on confirm).
- `baristas`: id, cafe_id FK, phone (unique), name, password_hash (BCrypt), role (`BARISTA|OWNER`),
  locale, is_active. Seed demo: phone `+77770000001`, password `demo1234`, OWNER of first cafe.
- `refresh_tokens`: id, principal_type (`USER|BARISTA`), principal_id, token_hash, expires_at, revoked.
- `otp_requests`: as above.
- `reviews`: id, cafe_id, user_id, rating (1–5), text, created_at. Unique (cafe_id, user_id) — upsert.
  On write, recalc cafe rating_avg/rating_count.
- `favorites`: user_id, cafe_id (composite PK).

### 1.2 Business rules (RedemptionService)

All in `Asia/Almaty`:
1. QR token valid & not expired & jti not already used.
2. User has ACTIVE subscription, `period_end >= today`, `coffees_used < coffees_total`.
3. Workdays only: Mon–Fri (holiday calendar = TODO comment).
4. Daily limit: confirmed redemptions today < 2.
5. On scan → create PENDING redemption (reserves the jti). On confirm (with `menuItemId`,
   must belong to barista's cafe & available) → CONFIRMED, increment `coffees_used`.
   On cancel / 2-min timeout → CANCELLED/EXPIRED, jti stays burned (customer just refreshes QR).
   `coffees_used` incremented ONLY on confirm.

### 1.3 QR token

Stateless signed token (separate HMAC secret from auth JWT): JWT with claims
`sub=userId, jti=random-uuid, exp=now+40s, typ=qr`. Customer app calls `GET /qr/current` and
refreshes every 30 s. One-time use enforced by `redemptions.qr_jti` unique constraint.
QR content string: the raw JWT.

### 1.4 REST API

All customer endpoints require `Authorization: Bearer <access>` unless marked public.
`Accept-Language: ru|kk` resolves localized fields (default from user's stored locale, then ru).

Auth (public):
- `POST /auth/otp/request` `{phone}` → `{ttlSeconds:300, resendAfterSeconds:45, devCode?}`
- `POST /auth/otp/verify` `{phone, code}` →
  existing user: `{status:"OK", accessToken, refreshToken, user:UserDto}`
  new phone: `{status:"NEW_USER", registrationToken}` (short-lived JWT, 15 min, typ=reg)
- `POST /auth/register` `{registrationToken, name, gender, cityId, locale}` → `{accessToken, refreshToken, user}`
- `POST /auth/refresh` `{refreshToken}` → new pair (rotation)
- `POST /auth/logout` `{refreshToken}` → revoke

Me:
- `GET /me` → UserDto `{id, phone, name, gender, city:CityDto, locale, avatarUrl}`
- `PATCH /me` `{name?, gender?, cityId?, locale?, avatarUrl?}` → UserDto (locale change persists to DB)
- `DELETE /me` → soft delete + revoke tokens → 204

Cities (public):
- `GET /cities` → `[{id, name, nameRu, nameKk, lat, lon}]`
- `GET /cities/resolve?lat=&lon=` → nearest active city

Cafes:
- `GET /cafes?cityId=&lat=&lon=&openNow=&minRating=&favorites=&sort=distance|rating&search=` →
  `[CafeDto]` where CafeDto = `{id, name, description, address, lat, lon, photoUrl, tags:[string],
  rating, ratingCount, isOpenNow, todayHours:"07:00–22:00", distanceKm?, isFavorite}`
- `GET /cafes/{id}` → CafeDto + `hours:[{dayOfWeek, opensAt, closesAt, isClosed}]` + `menu:[MenuItemDto]`
- `GET /cafes/{id}/menu` → `[{id, name, nameRu, nameKk, category, volumeMl, extraCharge, isAvailable}]`
- `PUT /cafes/{id}/favorite` / `DELETE /cafes/{id}/favorite`
- `GET /cafes/{id}/reviews` → `[{id, userName, rating, text, createdAt}]`
- `POST /cafes/{id}/reviews` `{rating, text}` (upsert own)

Plans & subscription:
- `GET /plans` (public) → `[{id, name, coffeesPerMonth, priceKzt, badge, colorHex}]`
- `GET /subscriptions/current` → 404 code `NO_SUBSCRIPTION` or
  `{id, plan:PlanDto, status, periodStart, periodEnd, coffeesTotal, coffeesUsed, coffeesLeft,
   todayUsed, todayLimit:2, autoRenew, daysLeft, workdayToday:bool}`
- `POST /subscriptions/checkout` `{planId, provider:"MOCK"|"KASPI"}` →
  `{paymentId, status, checkoutUrl?}` — MOCK provider immediately succeeds and activates the
  subscription (period = today .. today+30d); if an ACTIVE one exists → starts after its period_end
  (renewal) with status PENDING… for MVP: replace/extend — extend period_end by 30d and add coffees.
  Keep it simple & documented.
- `POST /subscriptions/auto-renew` `{enabled}` 
- `GET /redemptions?page=0&size=20` → history `[{id, cafeName, menuItemName, confirmedAt}]`
- `GET /stats` → `{coffeesUsed, coffeesLeft, daysLeft, cafesVisited, currentStreakDays}`

QR:
- `GET /qr/current` → `{token, expiresAt, ttlSeconds:40, refreshInSeconds:30}`

Payments:
- `POST /payments/webhook/{provider}` (public, TODO signature verification) — Kaspi stub.

Barista (`/barista/**`, role BARISTA/OWNER):
- `POST /barista/auth/login` `{phone, password}` → `{accessToken, refreshToken, barista:{id, name,
  role, locale, cafe:{id, name, address}}}`
- `POST /barista/auth/refresh`, `POST /barista/auth/logout`
- `GET /barista/me` / `PATCH /barista/me` `{locale?, name?}`
- `POST /barista/scan` `{qrToken}` → 200 `{redemptionId, customer:{name, avatarUrl},
  allowance:{coffeesLeft, todayUsed, todayLimit}, menu:[MenuItemDto]}` or 4xx with error code:
  `QR_EXPIRED | QR_ALREADY_USED | NO_SUBSCRIPTION | SUBSCRIPTION_EXPIRED | DAILY_LIMIT_REACHED |
   NOT_A_WORKDAY | NO_COFFEES_LEFT`
- `POST /barista/redemptions/{id}/confirm` `{menuItemId}` → `{status:"CONFIRMED", customerName, menuItemName}`
- `POST /barista/redemptions/{id}/cancel`
- `GET /barista/redemptions/today` → `[{id, customerName, menuItemName, status, confirmedAt}]` + `{totalToday}`
- Menu management (OWNER or BARISTA — allow both for MVP):
  - `GET /barista/menu`
  - `POST /barista/menu` `{nameRu, nameKk, category, volumeMl?, extraCharge?, sortOrder?}`
  - `PATCH /barista/menu/{id}` (any field incl. `isAvailable`)
  - `DELETE /barista/menu/{id}`

### 1.5 Seed data

3 demo cafes in Almaty (Ritual Coffee / ул. Абая 14, Black Bear / пр. Достык 5, Nomad Brew /
ул. Панфилова 22) with real-ish lat/lon in Almaty, hours Mon–Fri 07:00–22:00, Sat–Sun 09:00–20:00,
tags, and 5–7 menu items each (Американо, Капучино, Латте, Флэт уайт, Раф (+200₸ extra), Какао,
Эспрессо) with kk translations (Американо, Капучино, Латте, Флэт уайт, Раф, Какао, Эспрессо — same
words acceptable). Demo barista as above. Cities and plans as above.

### 1.6 Runtime

- `backend/Dockerfile`: multi-stage `maven:3.9-eclipse-temurin-21` → `eclipse-temurin:21-jre`.
- Root `docker-compose.yml`: `postgres:16` (db `brewclub`, user/pass `brewclub`), `backend`
  (build ./backend, port 8080, depends_on postgres, env DB url + `APP_OTP_EXPOSE_DEV_CODE=true`).
- Config via env vars with sane defaults in `application.yml` (JWT secrets defaulted for dev with
  a comment to override in prod).

---

## 2. Flutter apps — shared conventions

- Flutter 3.41 / Dart 3.x. State: Riverpod (`flutter_riverpod`). HTTP: `dio`.
  Storage: `flutter_secure_storage` (tokens) + `shared_preferences` (onboarding flag, locale cache).
- Localization: `flutter_localizations` + gen-l10n (`l10n.yaml`, `app_ru.arb` + `app_kk.arb`),
  locale switch updates backend (`PATCH /me {locale}` / `PATCH /barista/me`) and app instantly.
  ALL user-visible strings go through l10n — no hardcoded Russian in widgets.
- API base URL: `ApiConfig.baseUrl` const, default `http://localhost:8080/api/v1`, overridable via
  `--dart-define=API_BASE_URL=...` (Android emulator note: `http://10.0.2.2:8080/api/v1`).
- Dio interceptor: attach access token + `Accept-Language`; on 401 → refresh once → retry; on
  refresh failure → logout to auth screen.
- Error handling: map backend `code` to localized message; show themed snackbar/sheet.
- Design tokens: see `docs/DESIGN_TOKENS.md`. Fonts via `google_fonts`: headings **Playfair Display**
  (Cyrillic ok), body **Inter** (Cyrillic + Kazakh ә ғ қ ң ө ұ ү һ і ok). Do NOT use Outfit/Fraunces
  (no Cyrillic).
- Android: INTERNET permission; `usesCleartextTraffic=true` for dev http. Camera permission in
  barista app (mobile_scanner adds it, verify). Location permission in customer app (`geolocator`).

## 3. customer_app (brewclub)

Flow: Splash (animated cup + steam + logo, ~2.5 s, pure Flutter animations) → Onboarding (3 slides,
only first launch) → Auth (hero, "Войти"/"Зарегистрироваться" — both lead to phone+OTP; register
additionally asks name/gender/city after OTP for new numbers, matching backend NEW_USER flow) →
Main. If tokens cached & refresh works → straight to Main.

Registration: phone (+7 mask), then OTP (4 boxes, auto-advance, resend timer 45 s, devCode auto-fill
in debug if backend returns it), then for new users: name, gender (2 buttons), city (bottom sheet
list from `GET /cities` + «📍 Определить автоматически» via geolocator → `GET /cities/resolve`),
language picker (Рус/Қаз).

Main scaffold — bottom nav, 5 items, center QR elevated & bigger:
1. **Кофейни** (map tab): toggle list/map. Map: `flutter_map` (OpenStreetMap tiles) with cafe
   markers (amber = open, dim = closed), user location dot, tap marker → bottom sheet card.
   List: cards (photo, name, address, rating stars, review count, hours, open/closed chip, tags,
   distance). Filters: chips «Все / Открыто / Топ 4.7+ / Избранные» + search field. Tap card →
   **Cafe detail screen**: photo header, hours per day, tags, menu (grouped by category, with
   «+N ₸» for extraCharge), reviews list + leave review (stars + text), favorite toggle.
2. **Подписка**: current subscription card (plan, period, progress bar), plan grid (Base/Plus/Max
   with badges), «Оплатить/Продлить» → checkout (MOCK: instant success animation), auto-renew
   switch, payment history is TODO.
3. **QR** (center): cream card with REAL QR (`qr_flutter` QrImageView rendering backend token),
   30 s countdown ring, auto-refresh, scan-line animation, code refresh with subtle scale/fade.
   If no active subscription → locked state with CTA to Подписка tab. Keep screen awake
   (`wakelock_plus`).
4. **Кофе** (counter): big animated donut (TweenAnimationBuilder) with coffeesLeft/total, today's
   2 slots (used/available with animation), stats grid (used, left, days left, cafes visited,
   streak), redemption history list (cafe, drink, date). Pull-to-refresh.
5. **Профиль**: avatar (pick from gallery `image_picker`, MVP: store as base64/URL — if upload is
   heavy, keep local + TODO), name/phone/city, edit sheet (name, gender, city), language switcher
   (Русский / Қазақша) persisting to backend, plan info, support links, «Выйти» (confirm dialog),
   «Удалить аккаунт» (double confirm, calls DELETE /me).

Polish: fade/slide page transitions, hero on cafe photo, haptics on QR refresh and redemption,
empty states, loading shimmers optional. When barista confirms a redemption, the QR tab (which
polls `subscriptions/current` on refresh cycle) shows a celebratory "Кофе засчитан ☕" overlay when
todayUsed increases.

## 4. barista_app (brewclub_barista)

Light "cream" theme (inverted palette — bg cream #F5EDD8, espresso text) to visually distinguish
from customer app. Same l10n ru/kk.

Flow: Splash → Login (phone + password) → Main.

Main scaffold — bottom nav 3 items with **big central SCAN button** (elevated circle, amber,
camera/scan icon, larger than others):
1. **Смена** (today): counter of redemptions today, live list (name, drink, time, status), pull-to-refresh.
2. **СКАН** (center, big): opens full-screen camera scanner (`mobile_scanner`), amber frame overlay
   with corner brackets + animated scan line, torch toggle. On QR detected → POST /barista/scan →
   result sheet: customer name+avatar, allowance («Сегодня 1 из 2», «Осталось 16»), then drink
   picker (menu grid grouped by category, extraCharge shown) → big «Подтвердить» → success screen
   (green check animation, customer name + drink) → back to scanner. Error codes → clear red sheet
   with localized reason (already used / limit / expired subscription / weekend etc) + «Сканировать
   ещё». Debounce duplicate detections of the same code.
3. **Меню/Профиль**: cafe info, menu management — list with availability switches, add/edit sheet
   (nameRu, nameKk, category, volume, extraCharge), delete with confirm; locale switch; logout.

## 5. Verification requirements

- Backend must compile: verify via `docker build` (or `mvn -q compile` inside maven docker image).
- Flutter apps: `flutter analyze` must pass with no errors (warnings/infos acceptable);
  `flutter gen-l10n` runs clean.
