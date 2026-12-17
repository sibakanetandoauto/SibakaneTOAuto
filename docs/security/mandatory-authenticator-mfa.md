# Mandatory authenticator MFA — deployment notes

Sibakane T & O Auto requires TOTP authenticator verification for every staff role: admin, hunter and dealership.

## Before deployment

1. Back up the production D1 database.
2. Confirm the existing `sessions` table matches the current application schema.
3. Generate a dedicated 32-byte encryption key locally. For example:
   ```sh
   openssl rand -base64 32
   ```
4. Add the generated value as a **Worker secret** named `TOTP_ENCRYPTION_KEY` in the Cloudflare Worker settings. Do not commit it, put it in source control, or send it in chat. Keep a secure offline copy; losing it makes enrolled authenticator secrets undecryptable.
5. Apply `migrations/0002_mandatory_totp_mfa.sql` to the correct D1 database once. This migration adds `sessions.mfa_verified`, the encrypted factor table, recovery-code table and short-lived login-challenge table.
6. Deploy the Worker only after the secret and migration are in place.

## First login after deployment

All existing sessions have `mfa_verified = 0` by default and are rejected. Each staff user signs in with their existing password, then enrols an authenticator using the displayed manual TOTP setup key. The user must verify a current six-digit code before a verified session is created. Ten one-time recovery codes are displayed once after enrolment.

## Operational notes

- The TOTP secret is encrypted at rest with AES-GCM; the encryption key is held as a Cloudflare Worker secret.
- Login challenges expire after five minutes and are limited to five failed attempts.
- Recovery-code redemption is atomic and each code can be used once.
- Recovery codes are stored as SHA-256 hashes, not plaintext.
- The current enrolment screen supports manual secret entry in authenticator apps. A QR-code convenience flow is not included in this first implementation.
- This change does not automatically migrate the existing SHA-256 password hashes to a slow password hash. Password-storage hardening remains a separate required production-security task.
- Test enrolment, TOTP verification, invalid-code lockout, recovery-code single-use, logout and session expiry in a non-production D1 database before enabling this in production.
