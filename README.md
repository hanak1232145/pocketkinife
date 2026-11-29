# PocketKnife

SwiftUI-приложение для iPhone: фон + несколько прямоугольных областей, которые
«оживают» (сдвиг, поворот, масштаб с пружиной) при запуске приложения и при
каждом возвращении из фона.

Требования: **iOS 27.0+** (работает и на iOS 27.2.1), **Xcode 27+**.

Про версию: минимальная версия системы задаётся только major.minor — в проекте
стоит `27.0`, ставить «27.2.1» в Deployment Target нельзя и не нужно: приложение,
собранное под 27.0, устанавливается и на 27.2.1. Если нужна совместимость со
старыми телефонами, поменяйте `27.0` на нужное значение в `project.yml`
(например, `18.0`) — код использует только API, стабильные с iOS 17.


## Что внутри

```
PocketKnife/
├── project.yml                     # описание проекта для XcodeGen
├── .github/workflows/build.yml     # сборка .ipa на GitHub Actions
└── PocketKnife/
    ├── PocketKnifeApp.swift      # точка входа, @StateObject хранилища
    ├── Models/
    │   ├── MotionRegion.swift      # модель области (геометрия + анимация)
    │   └── MotionCurve.swift       # spring / easeInOut
    ├── Store/
    │   └── ProjectStore.swift      # сохранение в Documents + автозапись
    ├── Support/
    │   ├── Geometry.swift          # вписывание картинки, нормализация рамок
    │   └── UIImage+Prepared.swift  # уменьшение фото перед сохранением
    └── Views/
        ├── MainScreen.swift        # главный экран + пустое состояние
        ├── PictureStage.swift      # фон и живые области
        ├── AnimatedRegionView.swift# вырезанный участок + анимация
        ├── EditorScreen.swift      # редактор
        ├── EditableRegion.swift    # рамка: перетаскивание и ресайз
        └── RegionControls.swift    # ползунки настроек области
```

Как это работает:

- Геометрия области хранится в нормализованных координатах 0…1 относительно
  картинки, поэтому всё одинаково выглядит на разных экранах.
- Каждая область — это вырезанный из фона участок, наложенный ровно поверх
  оригинала. В покое шва не видно; при активации участок уезжает, поворачивается
  и масштабируется.
- Запуск анимации — смена `runID`. Главный экран делает это в `onAppear`,
  в `onChange(of: scenePhase)` при переходе в `.active` (это и есть возврат из
  фона) и после закрытия редактора.
- Сохранение: `Documents/PocketKnife/background.jpg` и
  `Documents/PocketKnife/project.json`. Список областей пишется автоматически
  с задержкой 0,25 с, картинка — в момент загрузки.

## Сборка на Mac

### Вариант 1 — XcodeGen (рекомендуется)

```bash
brew install xcodegen
cd PocketKnife
xcodegen generate
open PocketKnife.xcodeproj
```

В Xcode: таргет `PocketKnife` → Signing & Capabilities → выберите свою Team
(бесплатный Apple ID подойдёт), подключите iPhone и нажмите Run.

### Вариант 2 — вручную, без XcodeGen

1. Xcode → File → New → Project → iOS → App.
2. Product Name: `PocketKnife`, Interface: **SwiftUI**, Language: **Swift**.
3. Удалите созданные `ContentView.swift` и `PocketKnifeApp.swift`.
4. Перетащите папку `PocketKnife/PocketKnife` из этого проекта в навигатор
   Xcode, выбрав «Create groups» и отметив галочкой свой таргет.
5. Deployment Target = iOS 27.0, выберите Team и запускайте.

### Получение .ipa из Xcode

1. Product → Destination → **Any iOS Device (arm64)**.
2. Product → Archive.
3. В Organizer: Distribute App → **Development** (или Ad Hoc) → Export.
   На выходе — папка с `PocketKnife.ipa`.

Для установки на чужой iPhone нужен UDID устройства в профиле, либо
используйте Development-подпись со своим Apple ID и устанавливайте через
Xcode / Apple Configurator.

## Сборка без Mac — GitHub Actions

1. Залейте папку `PocketKnife` в репозиторий GitHub (ветка `main`).
2. Actions → **Build unsigned IPA** → Run workflow (или просто сделайте push).
3. Через ~5–8 минут скачайте артефакт `PocketKnife-unsigned-ipa` —
   внутри `PocketKnife-unsigned.ipa`.

Что делает workflow: ставит XcodeGen, генерирует `PocketKnife.xcodeproj`,
собирает Release-архив для устройства **без подписи**
(`CODE_SIGNING_ALLOWED=NO`), упаковывает `.app` в `Payload/` и заворачивает в zip
с расширением `.ipa`.

### Что делать с неподписанным .ipa

iOS не устанавливает неподписанные приложения, поэтому файл нужно подписать:

- **Sideloadly / AltStore / SideStore** на Windows или Mac — вход своим Apple ID,
  приложение подписывается на 7 дней (бесплатный аккаунт) или на год
  (платный Developer Program);
- **Mac + Xcode**: `Devices and Simulators` → «+» → выбрать `.ipa`
  (предварительно подписав сборку своим профилем);
- **Apple Developer Program**: оформите Ad Hoc / Development профиль и
  подпишите архив (`xcodebuild -exportArchive` с `ExportOptions.plist`).

Если нужна подписанная сборка прямо в CI, добавьте в workflow сертификат
(`p12` в base64) и provisioning-профиль в secrets, затем собирайте с
`DEVELOPMENT_TEAM`, `CODE_SIGN_STYLE=Manual` и `-exportArchive`.

## План: как установить на iPhone (Windows, без Mac)

Нужно: iPhone с iOS 27.2.1, кабель, Apple ID, Windows 10/11, ~15–20 минут.
iPhone подписывает приложения только своим Apple ID, поэтому сборка из CI
неподписанная и подписывается уже на компьютере через Sideloadly.

**1. Выложить проект на GitHub (5 мин)**

Создайте пустой репозиторий на github.com, затем в папке `PocketKnife`
(там, где лежит `project.yml`):

```bash
git init
git add .
git commit -m "PocketKnife app"
git branch -M main
git remote add origin https://github.com/ВАШ_ЛОГИН/pocketknife.git
git push -u origin main
```

Можно и без git: на странице репозитория «Add file → Upload files» и
перетащить `project.yml`, папку `PocketKnife` и папку `.github`.

**2. Собрать .ipa в облаке (5–8 мин)**

GitHub → вкладка **Actions** → **Build unsigned IPA** → **Run workflow**
(или просто дождитесь запуска после push). Когда job станет зелёным, откройте
его и скачайте артефакт `PocketKnife-unsigned-ipa`. Внутри zip лежит
`PocketKnife-unsigned.ipa` — распакуйте.

**3. Подготовить Windows и iPhone**

- Поставьте iTunes из Microsoft Store (нужен для драйверов устройства).
- Подключите iPhone кабелем, на телефоне нажмите «Доверять этому компьютеру».
- Установите **Sideloadly** с sideloadly.io.

**4. Подписать и установить (5 мин)**

1. Откройте Sideloadly, перетащите в него `PocketKnife-unsigned.ipa`.
2. В поле Apple ID введите свой Apple ID.
3. Если включена двухфакторка — на appleid.apple.com создайте «Пароль
   приложения» и вставьте его вместо обычного пароля.
4. Нажмите **Start**, дождитесь «Done». Приложение появится на домашнем экране.

**5. Разрешить запуск на iPhone**

1. Настройки → Основные → **VPN и управление устройством** → профиль
   разработчика → **Доверять**.
2. Настройки → Конфиденциальность и безопасность → **Режим разработчика** →
   включить → перезагрузить телефон → подтвердить.
3. Запустите «PocketKnife».

**6. Сроки и повторная установка**

- Бесплатный Apple ID: приложение живёт **7 дней**, потом перестаёт
  открываться. Подключите телефон и снова нажмите Start в Sideloadly —
  данные и настройки сохранятся (bundle ID тот же).
- Лимиты бесплатного аккаунта: 3 приложения и 10 App ID в неделю.
- Платный Apple Developer Program: подпись на год.
- Ошибка `Unable to install` — удалите старое приложение с телефона или
  поменяйте Bundle ID в Sideloadly (например, `com.вашеимя.pocketknife`).

**Альтернативы**

- **Mac + Xcode**: открыть проект, выбрать iPhone и нажать Run — ставится
  сразу, без CI и Sideloadly.
- **AltStore / SideStore**: та же подпись своим Apple ID, но с автопереподписью
  по Wi-Fi (нужен AltServer на компьютере).

## Использование

1. Откройте редактор (кнопка с ползунками или «Рамки»).
2. Загрузите фон (иконка фото в правом верхнем углу или «Выбрать фото»).
3. «Добавить» — появится рамка. Тяните её за тело, чтобы двигать, за белые
   кружки по углам — чтобы менять размер.
4. Ползунки: смещение X/Y (в % от размера картинки), поворот, масштаб,
   длительность, кривая (пружина или easeInOut).
5. «Показать рамки» — переключатель чистого результата без границ.
6. «Предпросмотр» — проиграть анимацию прямо в редакторе.
7. «Сбросить в исходное положение» — обнулить движение выбранной области.
8. «Готово» → главный экран сразу проигрывает анимацию. Дальше — кнопка
   «Проиграть» или сворачивание/разворачивание приложения.

## Заметки

- Минимальная версия системы задана в двух местах `project.yml`
  (`options.deploymentTarget.iOS` и `IPHONEOS_DEPLOYMENT_TARGET`) — сейчас `27.0`.
  Xcode 17/26 этот таргет не соберёт: нужен SDK iOS 27.
- Код под iOS 27 не менялся: используются только стабильные API
  (`scenePhase`, `PhotosPicker`, `onChange(of:)` с двумя параметрами,
  `Animation.spring`), они не помечены устаревшими.
- Фото уменьшается до 2048 px по длинной стороне перед сохранением.
- Ползунок смещения — доля размера картинки, а не пункты: движение выглядит
  одинаково на iPhone SE и на iPad.
- `scenePhase == .active` покрывает и первый запуск, и возврат из фона
  (`willEnterForeground`), отдельная подписка на уведомление не нужна.
- Если Xcode ругается на версию Swift, проверьте, что в Build Settings стоит
  `SWIFT_VERSION = 5.0` — именно это задаёт `project.yml`.
