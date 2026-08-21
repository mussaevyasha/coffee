# brewclub backend

Spring Boot 3.4 / Java 21 / PostgreSQL 16 backend for the brewclub coffee subscription platform.
Context path: `/api/v1`.

## Run (recommended: Docker Compose)

From the repo root:

```bash
docker compose up --build
```

This starts:
- `postgres:16` on `localhost:5432` (db/user/password: `brewclub`)
- the backend on `http://localhost:8081` (built via the multi-stage `backend/Dockerfile`)

Schema is auto-managed (`ddl-auto=update`) and the `DataSeeder` idempotently seeds
cities, plans, 3 demo Almaty cafes (hours, tags, menus) and a demo barista on first start.

Swagger UI: **http://localhost:8081/api/v1/swagger-ui.html**

## Demo credentials

- **Barista app** (`POST /api/v1/barista/auth/login`): phone `+77770000001`, password `demo1234`
  (OWNER of Ritual Coffee).
- **Customer app**: any Kazakh number, e.g. `+77001234567` — see OTP dev code below.

## OTP dev code

Login is WhatsApp-OTP based. In dev there is no real WhatsApp sending: the default
`LoggingWhatsAppSender` writes the code to the backend log, and because docker-compose sets
`APP_OTP_EXPOSE_DEV_CODE=true`, `POST /auth/otp/request` also returns the code directly in the
response as `devCode`:

```json
{ "ttlSeconds": 300, "resendAfterSeconds": 45, "devCode": "1234" }
```

The apps auto-fill this in debug builds. Set `APP_OTP_EXPOSE_DEV_CODE=false` (default) to hide it.
OTP rules: 4 digits, TTL 5 min, max 5 attempts, resend cooldown 45 s.

## Environment variables (production)

| Variable | Purpose | Dev default |
| --- | --- | --- |
| `DB_URL` | JDBC url | `jdbc:postgresql://localhost:5432/brewclub` |
| `DB_USER` / `DB_PASSWORD` | DB credentials | `brewclub` / `brewclub` |
| `APP_JWT_SECRET` | HMAC secret for access/registration JWTs (min 32 bytes) | dev value — **override in prod** |
| `APP_JWT_QR_SECRET` | Separate HMAC secret for QR tokens (min 32 bytes) | dev value — **override in prod** |
| `APP_OTP_EXPOSE_DEV_CODE` | Return OTP in API response (dev only!) | `false` |
| `APP_WHATSAPP_PROVIDER` | `logging` (dev) or `green-api` | `logging` |
| `APP_WHATSAPP_GREEN_API_ID` | Green API instance id | — |
| `APP_WHATSAPP_GREEN_API_TOKEN` | Green API token | — |
| `APP_PAYMENTS_KASPI_MERCHANT_ID` | Kaspi Pay merchant id (provider is a stub / TODO) | — |
| `APP_PAYMENTS_KASPI_API_KEY` | Kaspi Pay API key | — |

Payments in dev use the `MOCK` provider: `POST /subscriptions/checkout` with
`{"planId": "base", "provider": "MOCK"}` succeeds instantly and activates (or extends) the
subscription. The `KASPI` provider throws `PAYMENT_PROVIDER_NOT_CONFIGURED` until configured
and implemented (TODOs in `KaspiPaymentProvider` / `PaymentWebhookController`).

## Localization

`Accept-Language: ru|kk` (default `ru`). Error responses `{code, message, status}` carry
localized messages; localized entities return both `nameRu`/`nameKk` and a resolved `name`.

## Build locally without Docker

Requires JDK 21 + Maven:

```bash
mvn -q -DskipTests package && java -jar target/brewclub-api-0.1.0.jar
```
