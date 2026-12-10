# Plan: Local config overrides without modifying `application.yml`

Spring Boot (Grails 5) loads `./config/application.yml` from the working directory and it overrides the
packaged `application.yml`. An untracked file there keeps local settings out of `git status`/diffs.

## Steps

1. **Revert `application.yml`** to HEAD (`git restore grails-app/conf/application.yml`).
   Move `spring.devtools.restart.enabled: true` into the local file if wanted.
2. **Create `config/application.yml`** in the repo root containing only local overrides:
   - `bvp.tmpdir`
   - `images.home`
   - `elasticsearch.location`
   - `environments.development.dataSource` (url, username, password)
   - `environments.test.dataSource` (url, username, password)
   - `spring.devtools.restart.enabled`
3. **Ignore it locally.** Add `/config/` to `.git/info/exclude` (preferred, no shared files change),
   or to `.gitignore` if the team wants it shared.
4. **Optionally move secrets out.** Use env vars (e.g. `DB_PASSWORD`, referenced as `${DB_PASSWORD}`),
   or rely on the external `volunteer-portal-config.yml` loaded via `grails.config.locations`
   (paths are hardcoded to `/data/volunteer-portal/...`; a symlink would work but needs sudo on macOS).
5. **Verify.** Run `./gradlew bootRun` / `grails run-app` from the repo root. Confirm it connects to
   the local DB and that `git status` no longer lists `application.yml`.

## Caveats

- The working directory must be the repo root (IntelliJ run configs default to this).
- Rotate any DB password that was ever pushed or shared.
- Fallback if step 2 doesn't take effect: `git update-index --skip-worktree grails-app/conf/application.yml`
  (fragile on pulls; avoid if possible).
