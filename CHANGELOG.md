# Changelog

## 0.2.2 — 2026-12-24

### Fixed

- `clear_blank = true` no longer writes `nil` for a scoped path whose key is missing from the auth hash. A missing key
  means the value is unknown, even when its scope was granted. `Mappings::EMAIL_VERIFIED` was affected: every login
  cleared the column with `omniauth-ssoprovider` 0.1.2, which never sets `extra.email_verified`, and with 0.2.0 when the
  server didn't send the value.

### Documentation

- README and `Mappings::ADMIN`: with `/oauth/userinfo` or `userinfo: false`, `omniauth-ssoprovider` 0.2.0 leaves
  `extra.roles` out instead of sending `[]`, so `ADMIN` leaves the flag untouched.
- README and `examples/rails/`: the setup is written for `omniauth-ssoprovider` 0.2.0. It mounts `:ssoprovider` by name,
  also in Devise, and drops `strategy_class`, `user_info_url` and `scope`.

## 0.2.1 — 2026-12-24

Documentation, fixtures and CI. The code in `lib/` behaves as in 0.2.0.

- **`on_conflict: :link` now takes effect against SecureSSOHub. Check whether you want it.** The hub confirms email
  addresses and sends `email_verified: true`, so `:link` really attaches a hub account to an existing local row with the
  same address. Before, the hub always sent `false` and `:link` always raised. Use `:link` only if your app verified its
  own addresses too: otherwise whoever registered the address locally beforehand shares the row after the link.
  `:raise` stays the default.
- README: with `omniauth-ssoprovider` 0.1.2, `:link` needs
  `config.email_verified_path = 'extra.raw_info.email_verified'`. The setting existed but wasn't documented.
- README: the auth hash example shows `credentials`, which omniauth-oauth2 always adds, and `email_verified: true`.
- README: an auth hash without roles means "unknown", not "none", because the hub sends roles only from
  `/api/v1/userinfo`.

### Internal

- Both auth hash fixtures have `credentials` and `email_verified: true`. New specs cover `:link` with the 0.1.2 auth
  hash.
- CI also runs on Ruby 4.0, with the newest releases instead of the lockfile (Active Record 8.1).
- `Gemfile.lock` refreshed. It had omniauth 2.1.4, affected by CVE-2026-63183 (fixed in 2.2.0).

## 0.2.0 — 2026-09-24

### Breaking

- The default `mappings` are now `{ email: 'info.email', name: 'info.name' }` (was `{}`).
- `nil` is the only value skipped when syncing. `false`, `''` and `[]` are now written. In 0.1.0 anything not
  `present?` was skipped, so a revoked flag could never be saved as `false`.
- A blank uid now raises `OmniauthSyncer::MissingIdentityError`. In 0.1.0, `find_or_initialize_by(uid: nil)` could
  return an unrelated user.
- Another row holding the incoming email now raises `OmniauthSyncer::ConflictError` by default. Before, it failed on
  the unique index or created a duplicate. Emails are compared case-insensitively. See `on_conflict`.
- `ControllerHelpers#sync_sso_user` is now private. It logs and re-raises any error, and returns `nil` when the sync
  is refused.
- The `Rails::Engine` is replaced by a Railtie. The example controller and initializer moved from the gem root to
  `examples/rails/`. Under an engine, Rails would have loaded them into every host app.
- Requires Ruby ≥ 3.1 and ActiveSupport ≥ 6.1.

### Added

- `provider_field`: look users up by `(provider, uid)` and store `auth['provider']`.
- `on_conflict: :raise | :link | :ignore` for "same email, different uid". `:link` attaches the uid only when the
  existing row has no uid and `email_verified` is true. Each conflict publishes `conflict.omniauth_syncer`.
- Mappings can be callables. `OmniauthSyncer::Mappings::ADMIN` and `EMAIL_VERIFIED` are ready-made hub mappings.
- `clear_blank`: write `nil` when the provider sent the attribute empty. It checks the granted scopes (`extra.scope`,
  or key presence in `extra.raw_info`) via `path_scopes`.
- `Configuration#validate!` and `OmniauthSyncer.validate!` raise `OmniauthSyncer::ConfigurationError` with a precise
  message. `SyncService` runs the same checks before every sync.
- `include_controller_helpers`: have the Railtie include `ControllerHelpers` into `ActionController::Base`.
- `ControllerHelpers` is required from `omniauth_syncer`.
- Two simultaneous first logins no longer fail with `ActiveRecord::RecordNotUnique`: the losing request retries the
  lookup once. The save runs in a savepoint, so the retry also works inside a host transaction.

### Fixed

- Path lookup no longer turns `false` into `nil`.

### Internal

- New spec suite against an in-memory SQLite database, with auth hash fixtures for strategy 0.2.0 and 0.1.2.
- Added RuboCop config for Ruby 3.1, GitHub Actions CI (Ruby 3.1–3.4), a `Rakefile` and a `.gitignore`.
- README rewritten around the `omniauth-ssoprovider` auth hash.

## 0.1.0

- Initial release.
