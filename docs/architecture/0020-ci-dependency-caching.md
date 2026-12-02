# 0020. CI dependency caching and retries

- Status: Accepted
- Date: 2026-12-01
- Refines: the CI of [0011](0011-monorepo-layout-and-tooling.md)

## Context

The Flutter CI job downloads on every run, from servers outside GitHub's
cache:

- the Gradle dependencies of `flutter build apk` from Maven Central and the
  Gradle Plugin Portal;
- the precompiled SQLite3MultipleCiphers libraries that the `sqlite3` build
  hook fetches from the package's GitHub release, once for the tests (Linux)
  and once per Android ABI.

After merging step 9 the job failed twice on `main` without a code change:
once with `618 jwt:expired` from the GitHub release download, once with
`429 Too Many Requests` from Maven Central. The same error from the release
download also occurs outside CI and goes away on the next attempt.

## Decision

- **Gradle:** `actions/setup-java`, already used, caches `~/.gradle/caches`
  and the wrapper (`cache: gradle`). The key covers the Gradle build files,
  the wrapper version and `pubspec.lock` (Flutter plugins add Android
  dependencies). The `enhanced` cache of `gradle/actions/setup-gradle` is not
  used because it is proprietary and adds a dependency for no extra need.
- **SQLite libraries:** `actions/cache` keeps
  `apps/mobile/.dart_tool/hooks_runner/shared/sqlite3`. The hook reuses a
  file there only when its SHA-256 matches the expected hash, otherwise it
  downloads again, so an older entry is restored by prefix without risk.
- **Retries:** `scripts/retry.sh` runs a command up to N times with a growing
  wait (30 s, 60 s). CI uses it for the first step that triggers the SQLite
  download (three attempts) and for `flutter build apk --debug` (two
  attempts). Analysis, formatting and tests are not retried, so a real
  failure is reported once.

### New dependency (rule 13)

`actions/cache` (GitHub, MIT): the only supported way to keep files between
runs that no setup action covers. No other new action or package.

## Consequences

- Warm runs download nothing from Maven Central or GitHub releases; a cold
  run (changed key) still downloads and can still fail after its retries.
- A build that fails for a real reason takes up to one minute longer before
  the job ends, because the APK build is tried twice.
- GitHub keeps caches for seven days without use and up to 10 GB per
  repository; these entries are small (SQLite libraries about 9 MB).

## Acceptance criteria

- The Flutter job restores the Gradle and SQLite caches on a second run with
  unchanged keys.
- `scripts/retry.sh` exits 0 on the first success, with the command's exit
  code after the last failed attempt, and 64 for wrong arguments.
