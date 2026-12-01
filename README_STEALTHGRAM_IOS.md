# StealthGram для iPhone (сборка .ipa через GitHub Actions для Scarlet)

Этот проект подготовлен на базе **Telegram-iOS 13.2 (Liquid Glass / iOS 26–27)** с интегрированными модулями **StealthGram**.

## Что уже встроено
- **Название приложения:** `StealthGram` (в `Telegram/BUILD` и `Config-Fork.xcconfig`).
- **StealthCore (`submodules/TelegramCore/Sources/Stealth/StealthCoreConfig.swift`):**
  - Режим призрака: отключение отправки отчётов о прочтении (`SynchronizePeerReadState`), статуса набора/записи (`ManagedLocalInputActivities`) и статуса «в сети» (`ManagedAccountPresence`).
  - **Радар активности (`StealthRadarStore`):** фиксация реальных серверных событий (набор текста в ЛС, чтение исходящих, выход в онлайн, смена имени/тега, правки сообщений).
  - **Защита экрана:** размытие окна при записи экрана (`AppDelegate` + `UIScreen.capturedDidChangeNotification`).
  - **Link Guard:** очистка трекинг-параметров (`utm_*`, `fbclid`, `gclid`, `yclid` и др.) и предупреждение перед открытием подозрительных ссылок.
- **Настройки на iOS (`submodules/SettingsUI/Sources/Stealth/StealthGramSettingsController.swift`):**
  - Вход через **Настройки → Конфиденциальность → StealthGram Приватность**.

## Как получить `StealthGram.ipa` через GitHub
1. Создай новый репозиторий на https://github.com (можно **Private**, чтобы не публиковать свои ключи, либо **Public** — для публичных репозиториев минуты GitHub Actions бесплатны без ограничений).
2. Загрузи содержимое папки `Telegram-iOS-master` в ветку `main` или `master`:
   ```bash
   cd Telegram-iOS-master
   git init
   git branch -M main
   git add .
   git commit -m "StealthGram iOS 13.2"
   git remote add origin https://github.com/<ТВОЙ_ЛОГИН>/<ТВОЙ_РЕПОЗИТОРИЙ>.git
   git push -u origin main
   ```
   *(Не обязательно, но рекомендуется для стабильной работы Telegram)*: добавь на GitHub в **Settings → Secrets and variables → Actions** два секрета `TELEGRAM_API_ID` и `TELEGRAM_API_HASH` с сайта https://my.telegram.org/apps.
3. Открой на GitHub вкладку **Actions** → выбери **Build StealthGram IPA** (запустится сам при `push` или по кнопке **Run workflow**).
4. Когда сборка завершится зелёной галочкой, скачай **`StealthGram.ipa`** из блока **Artifacts** (или из раздела **Releases**) и установи файл на iPhone через **Scarlet**.
