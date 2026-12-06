# Fastlane CI for Swift/iOS

This repository ships a ready-to-use Fastlane + GitHub Actions setup for building, testing, and distributing iOS apps без ручного ввода секретов GitHub (кроме GH_PAT и MATCH_DEPLOY_KEY, которые создаются/живут в секретах репо). Все прочие данные берутся из `secrets.json` и ключа `.p8` в корне.

## Required files in the repo root
- `secrets.json`
- `AuthKey_<APPSTORE_KEY_ID>.p8` (имя файла должно совпадать с `APPSTORE_KEY_ID` из `secrets.json`)

Файл `secrets.json` уже лежит в корне — просто подставьте свои значения.

### `secrets.json` template
```json
{
  "APPLE_EMAIL": "developer@example.com",
  "APPLE_TEAM_ID": "TEAMID123",
  "APP_TARGET_NAME": "MyApp",
  "IOS_BUNDLE_ID": "com.example.app",
  "MATCH_REPOSITORY": "certs-repo",
  "APPSTORE_ISSUER_ID": "00000000-0000-0000-0000-000000000000",
  "APPSTORE_KEY_ID": "ABC1234567"
}
```
GH_PAT и MATCH_DEPLOY_KEY берутся из секретов GitHub (инициализируются/обновляются в `iOS One-Time Setup`). Для локального запуска можно передать их через переменные окружения, если нужно.

## GitHub Actions workflows
- `Release iOS App` (`.github/workflows/main.yml`): builds and uploads to TestFlight via `fastlane ios release`.
- `Create Test iOS App` (`.github/workflows/release_and_test.yml`): produces a test IPA via `fastlane ios create_test_build` and uploads it as an artifact.
- `iOS One-Time Setup` (`.github/workflows/ios_setup.yml`): configures deploy keys/repos via `fastlane ios init_ci`.
- `Generate iOS Certs` (`.github/workflows/generate_certs.yml`): syncs certificates/profiles with Match.
- `Nuke Certificates` (`.github/workflows/nuke_all_certs.yml`): revokes certificates and provisioning profiles via Match.

Each workflow calls `./.github/scripts/load-secrets.sh`, which parses `secrets.json`, loads credentials into the job environment, and reads the `.p8` key from the repo root.

## Local usage
1. Install dependencies: `bundle install`.
2. Ensure `secrets.json` and the `.p8` key are present in the repo root.
3. Run the needed lane, e.g.:
   - `bundle exec fastlane ios release`
   - `bundle exec fastlane ios create_test_build`
   - `bundle exec fastlane ios sync_certificates`

`fastlane/secrets_loader.rb` automatically loads `secrets.json` and the `.p8` key for local runs if the relevant environment variables are not already set.
