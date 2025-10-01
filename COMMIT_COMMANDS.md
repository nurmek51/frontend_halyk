# Git Commit Commands (Conventional Commits)

Скопируйте и выполните команды по порядку (Ctrl+C → Ctrl+V в терминал):

---

## 1️⃣ Инфраструктура и конфигурация

```bash
git add .gitignore .dockerignore Dockerfile docker-build.sh nginx-proxy.conf
git commit -m "chore: update project configuration and add Docker support

- Update .gitignore with comprehensive Flutter patterns
- Add .dockerignore for Docker builds
- Add Dockerfile for containerization
- Add docker-build.sh script
- Add nginx-proxy.conf for web deployment"
```

---

## 2️⃣ Удаление устаревших зависимостей и файлов

```bash
git add -u assets/fonts/ design_assets/ ios/build/ ios/Podfile.lock test/profile_creation_test.dart test/widget_test.dart lib/api_test_page.dart lib/core/services/api_client.dart android/app/src/main/kotlin/com/example/halyk_ambassador_client/
git commit -m "chore: remove deprecated assets and build artifacts

- Remove Ubuntu fonts (replaced with Mabry Pro)
- Remove design assets from repository
- Remove iOS build cache and Podfile.lock
- Remove deprecated test files
- Remove old API test page
- Remove deprecated API client service
- Remove old MainActivity.kt"
```

---

## 3️⃣ Новые фичи и сервисы

```bash
git add lib/core/config/ lib/core/services/auth_api_service.dart lib/core/services/sms_api_service.dart lib/core/services/image_upload_service.dart lib/core/widgets/web_safe_image*.dart lib/features/auth/data/datasources/sms_auth_remote_datasource.dart lib/features/auth/data/models/sms_models.dart lib/features/auth/data/repositories/sms_auth_repository_impl.dart lib/features/auth/domain/repositories/sms_auth_repository.dart lib/features/auth/domain/usecases/send_sms_otp.dart lib/features/auth/domain/usecases/verify_sms_otp.dart lib/features/auth/domain/usecases/exchange_auth_token.dart lib/features/auth/domain/usecases/check_auth_status.dart lib/features/auth/domain/usecases/save_tokens.dart lib/features/auth/domain/usecases/get_cities.dart lib/features/auth/presentation/bloc/sms_auth_bloc.dart lib/features/auth/presentation/bloc/sms_auth_event.dart lib/features/auth/presentation/bloc/sms_auth_state.dart
git commit -m "feat: add SMS authentication and API configuration

- Add API configuration module with environment support
- Add SMS API service for OTP authentication
- Add auth API service for token management
- Add image upload service
- Add web-safe image widgets for cross-platform support
- Implement SMS auth data sources and repositories
- Add SMS auth use cases (send OTP, verify OTP)
- Add token exchange and auth status use cases
- Add SMS auth BLoC for state management"
```

---

## 4️⃣ Обновление существующих фич авторизации

```bash
git add lib/features/auth/data/datasources/auth_remote_datasource.dart lib/features/auth/data/datasources/profile_remote_datasource.dart lib/features/auth/data/repositories/auth_repository_impl.dart lib/features/auth/domain/repositories/auth_repository.dart lib/features/auth/domain/usecases/check_user_profile.dart lib/features/auth/domain/usecases/create_profile.dart lib/features/auth/domain/usecases/refresh_token.dart lib/features/auth/presentation/bloc/auth_bloc.dart lib/features/auth/presentation/pages/*.dart lib/features/auth/presentation/widgets/*.dart
git commit -m "refactor(auth): improve authentication flow and error handling

- Refactor auth remote data sources
- Update profile remote data source
- Improve auth repository implementation
- Update auth domain layer
- Enhance token refresh mechanism
- Improve auth BLoC with better error handling
- Update auth UI pages (phone input, OTP, profile creation, menu)
- Refactor auth widgets (city selection, logo, input fields)"
```

---

## 5️⃣ Обновление фич заявок (Applications)

```bash
git add lib/features/applications/data/datasources/application_remote_datasource.dart lib/features/applications/presentation/bloc/application_bloc.dart lib/features/applications/presentation/bloc/application_event.dart lib/features/applications/presentation/bloc/application_state.dart lib/features/applications/presentation/pages/*.dart lib/features/applications/presentation/widgets/application_card.dart
git commit -m "feat(applications): add application details and improve UI

- Update application remote data source
- Enhance application BLoC logic
- Add new application events and states
- Add application details page
- Improve application confirm page
- Update applications history page
- Enhance create application page with better UX
- Improve application card widget"
```

---

## 6️⃣ Обновление core слоя

```bash
git add lib/core/constants/app_text_styles.dart lib/core/network/auth_interceptor.dart lib/core/services/auth_service.dart lib/core/theme/app_theme.dart lib/injection_container.dart lib/main.dart
git commit -m "refactor(core): improve DI, interceptors and app initialization

- Update app text styles with Mabry Pro font
- Enhance auth interceptor with token refresh
- Improve auth service error handling
- Update app theme
- Refactor dependency injection container
- Improve main app initialization and error handling
- Add automatic token refresh mechanism"
```

---

## 7️⃣ Обновление зависимостей

```bash
git add pubspec.yaml pubspec.lock
git commit -m "build: update dependencies and add new packages

- Update flutter_bloc, dio, and other core packages
- Add flutter_dotenv for environment variables
- Add file_picker and image_picker packages
- Update iOS and Android SDK configurations"
```

---

## 8️⃣ Обновление Android конфигурации

```bash
git add android/app/build.gradle.kts android/build.gradle.kts android/app/src/main/res/mipmap-*/*.png android/app/src/main/res/drawable-*/ android/app/src/main/res/mipmap-anydpi-v26/ android/app/src/main/res/values/colors.xml android/app/src/main/kotlin/kz/
git commit -m "chore(android): update build config and app icons

- Update Android Gradle configuration
- Add new app launcher icons
- Add adaptive icons for Android
- Add new MainActivity with updated package name
- Add color resources"
```

---

## 9️⃣ Обновление iOS конфигурации

```bash
git add ios/Podfile ios/Runner.xcodeproj/project.pbxproj ios/Runner/Info.plist ios/Runner/Assets.xcassets/ "ios/Halyk Ambassador/"
git commit -m "chore(ios): update iOS project configuration and assets

- Update Podfile with new dependencies
- Update Xcode project configuration
- Add new app icons for all iOS devices
- Add Halyk Ambassador SwiftUI files
- Update Info.plist with new configurations"
```

---

## 🔟 Обновление macOS конфигурации

```bash
git add macos/Flutter/GeneratedPluginRegistrant.swift macos/Runner.xcodeproj/project.pbxproj macos/Runner.xcworkspace/contents.xcworkspacedata
git commit -m "chore(macos): update macOS project configuration

- Update macOS plugin registrant
- Update Xcode workspace configuration"
```

---

## 1️⃣1️⃣ Обновление Web конфигурации

```bash
git add web/favicon.png web/icons/*.png web/index.html web/manifest.json
git commit -m "chore(web): update web assets and configuration

- Update favicon and app icons
- Update web index.html
- Update web manifest for PWA support"
```

---

## 1️⃣2️⃣ Добавление тестов и документации

```bash
git add integration_test/ test/api_config_test.dart .cleanuplog.md README.md .env
git commit -m "docs: add integration tests and update documentation

- Add backend connection integration test
- Add API config test
- Add cleanup log documentation
- Update README with latest project info
- Update environment variables"
```

---

## 1️⃣3️⃣ Удаление .env.example (опционально, если не нужен)

```bash
git add -u .env.example
git commit -m "chore: remove .env.example file"
```

---

## ✅ Проверка статуса после всех коммитов

```bash
git status
```

---

## 🚀 Отправка всех коммитов в репозиторий

```bash
git push origin main
```

---

## 📝 Альтернатива: Один большой коммит (не рекомендуется)

Если хотите сделать один коммит вместо нескольких:

```bash
git add -A
git commit -m "feat: major project refactoring and feature additions

BREAKING CHANGE: Replace Ubuntu fonts with Mabry Pro

- Add SMS authentication flow
- Add API configuration module
- Add Docker support
- Update all authentication logic
- Improve error handling and token refresh
- Add image upload service
- Update Android/iOS/Web configurations
- Remove deprecated code and assets
- Add integration tests
- Update all dependencies"
```

---

**Рекомендация:** Используйте отдельные коммиты (1-13) для лучшей истории изменений! 🎯
