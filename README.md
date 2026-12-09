# win-setup-unattend

*[Читать на русском](#русская-версия)*

## A Quick Backstory

I am a lifelong computer enthusiast with so many years of hands-on experience that I am significantly older than Google🥸. Because of what I do, I frequently end up installing and configuring operating systems – both for myself and for friends and acquaintances. Over the years, I developed a standard checklist of tweaks I always apply right after installing Windows. To save myself from repeating the exact same clicks every single time, I decided to pack my routine into a Windows unattended answer file (`autounattend.xml`). Hopefully, this repository will save you some time too.

I must give credit where credit is due: the inspiration and foundation for this setup came from the wonderful [Unattend Generator by Christoph Schneegans](https://schneegans.de/windows/unattend-generator/). I highly recommend checking it out if you get interested in Windows unattended installations.

All the best!

---

## What This Script Does

This repository provides a ready-to-use `autounattend.xml` for **Windows 11 Pro (`amd64`)** along with a simple helper script (`apply-config.bat`) to customize the username, password, and computer name before installation.

### Key Features

- **Hardware & OOBE Bypasses:**
  - Bypasses Windows 11 TPM, Secure Boot, RAM, and CPU checks (`LabConfig`).
  - Bypasses the Microsoft Account requirement (`BypassNRO`) and creates a local Administrator account with unlimited password age.
  - Keeps Wi-Fi selection visible during OOBE (`HideWirelessSetupInOOBE = false`) while skipping online account screens.
- **Languages & Regional Settings:**
  - `en-US` display language and system locale, with **English (US)** and **Russian** keyboard layouts preconfigured.
- **Explorer & UI Tweaks:**
  - **Shows file extensions** for known file types (`HideFileExt = 0` applied to `DefaultUser`).
  - Shows **This PC**, **Control Panel**, and **Recycle Bin** icons on the desktop.
  - Displays all system tray icons and clears default pinned Start menu items.
- **Remote Access & Network:**
  - Enables **Remote Desktop (RDP)** with firewall rules, NLA (`UserAuthentication = 1`), and allows blank-password RDP (`LimitBlankPasswordUse = 0`).
  - Allows inbound **ICMPv4** and **ICMPv6** (ping) in Windows Firewall.
  - Disables Remote Assistance (`fAllowToGetHelp = 0`).
- **Power & Updates:**
  - On AC power: **never sleep**, **never hibernate**, turn off monitor after **45 minutes**.
  - Prevents automatic Windows Update restarts while a user is logged in and dynamically shifts Active Hours.
  - Prevents automatic BitLocker device encryption.
- **Debloat & Privacy:**
  - Removes preinstalled bloatware apps, optional capabilities, and features (Copilot, Recall, OneDrive, Clipchamp, Teams, Xbox apps, etc.).
  - Disables Bing web search in Start, Windows consumer suggestions/ads, and Edge first-run/background boost (and makes Edge uninstallable).

---

## How to Use

1. Copy `autounattend.xml`, `unattend.config.ini`, and `apply-config.bat` to the **root of your Windows 11 installation USB drive**.
2. Edit `unattend.config.ini` with your desired values:
   ```ini
   [Setup]
   UserName=User
   Password=
   ComputerName=Workstation-PC
   ```
3. Run `apply-config.bat` on Windows to inject those values into `autounattend.xml`.
4. Boot from the USB drive and install Windows 11 as usual.

### Software Installation (`Software/install.bat`)

You can run `Software\install.bat` after Windows setup to interactively select and install common apps via `winget`.

If a package (such as `Google.Chrome`) fails with `Installer hash does not match` (exit code `-1978335215`) because the vendor updated the installer before the `winget` manifest was updated, you can override the hash check:

1. Open a terminal **as Administrator** and enable the override setting (once):
   ```cmd
   winget settings --enable InstallerHashOverride
   ```
2. Open a **regular (non-admin)** terminal and run the installation with `--ignore-security-hash`:
   ```cmd
   winget install --id=Google.Chrome -e --ignore-security-hash --accept-package-agreements --accept-source-agreements
   ```
   *(Note: `winget` blocks `--ignore-security-hash` when running as Administrator. You can disable the setting afterward with `winget settings --disable InstallerHashOverride`.)*

---

<a name="русская-версия"></a>
# win-setup-unattend (Русская версия)

## Небольшая предыстория

Я большой энтузиаст компьютеров с многолетним опытом – настолько многолетним, что я существенно старше, чем Google🥸. По роду своей деятельности мне часто приходится устанавливать и настраивать операционные системы и помогать с этим моим друзьям и знакомым. Я привык делать определённый набор настроек после установки Windows и, чтобы не тратить время на одни и те же действия вручную, решил собрать всё в файл автоматических ответов установщика Windows (`autounattend.xml`). Возможно, кому-то этот сценарий тоже сэкономит время.

Должен упомянуть, что вдохновение и основу для этого сценария я получил на замечательном сайте-генераторе [schneegans.de/windows/unattend-generator/](https://schneegans.de/windows/unattend-generator/), который искренне рекомендую почитать всем, кто заинтересовался этой темой.

Всех благ!

---

## Что делает этот скрипт

В репозитории лежит готовый файл ответов `autounattend.xml` для **Windows 11 Pro (`amd64`)**, а также пара вспомогательных файлов (`unattend.config.ini` и `apply-config.bat`), позволяющих быстро подставить нужное имя пользователя, пароль и имя компьютера перед установкой.

### Основные возможности

- **Обход ограничений и OOBE:**
  - Обход проверок TPM, Secure Boot, объёма RAM и CPU (`LabConfig`).
  - Обход обязательного входа в учётную запись Microsoft (`BypassNRO`) и автоматическое создание локального администратора с бессрочным паролем.
  - Экран выбора Wi-Fi в OOBE оставлен активным, а экраны онлайн-аккаунта скрыты.
- **Языки и раскладки:**
  - Интерфейс системы `en-US`, сразу добавлены раскладки клавиатуры **English (US)** и **Русская**.
- **Проводник и интерфейс:**
  - Включено **отображение расширений известных файлов** (`HideFileExt = 0` через профиль `DefaultUser`).
  - На рабочий стол выведены значки **Этот компьютер**, **Панель управления** и **Корзина**.
  - Включено отображение всех значков в трее, очищены закреплённые плитки меню «Пуск».
- **Удалённый доступ и сеть:**
  - Разрешён **Удалённый рабочий стол (RDP)**: правило брандмауэра, NLA и возможность входа по RDP с пустым паролем (`LimitBlankPasswordUse = 0`).
  - Разрешены входящие **ICMPv4** и **ICMPv6** (ping) в брандмауэре Windows.
  - Отключена «Удалённая помощь» (`fAllowToGetHelp = 0`).
- **Питание и обновления:**
  - При работе от сети: **не засыпать**, **не уходить в гибернацию**, отключать монитор через **45 минут**.
  - Отключена автоматическая перезагрузка после обновлений при активном пользователе и настроено автоматическое смещение активных часов.
  - Отключено автоматическое шифрование BitLocker.
- **Очистка и приватность:**
  - Удаляются предустановленные UWP-приложения и лишние компоненты (Copilot, Recall, OneDrive, Clipchamp, Teams, Xbox и др.).
  - Отключены поиск Bing в меню «Пуск», рекламные рекомендации Windows, автозапуск и фоновый режим Edge (с возможностью удаления Edge).

---

## Как использовать

1. Скопируйте `autounattend.xml`, `unattend.config.ini` и `apply-config.bat` в **корень установочной флешки Windows 11**.
2. Откройте `unattend.config.ini` и укажите нужные параметры:
   ```ini
   [Setup]
   UserName=User
   Password=
   ComputerName=Workstation-PC
   ```
3. Запустите `apply-config.bat` на Windows – скрипт автоматически обновит `autounattend.xml` вашими значениями.
4. Загрузитесь с флешки и установите Windows 11.

### Установка программ (`Software/install.bat`)

После установки Windows можно запустить `Software\install.bat`, чтобы выбрать в графическом окне нужные программы и установить их через `winget`.

Если при установке пакета (например, `Google.Chrome`) возникает ошибка `Installer hash does not match` (код `-1978335215`) — это означает, что разработчик обновил файл установщика быстрее, чем обновился манифест в репозитории `winget`. Чтобы обойти проверку хэша вручную:

1. Откройте терминал **от имени администратора** и один раз разрешите переопределение хэша:
   ```cmd
   winget settings --enable InstallerHashOverride
   ```
2. Откройте **обычный терминал (без прав администратора)** и запустите установку с флагом `--ignore-security-hash`:
   ```cmd
   winget install --id=Google.Chrome -e --ignore-security-hash --accept-package-agreements --accept-source-agreements
   ```
   *(Примечание: при запуске от имени администратора `winget` блокирует `--ignore-security-hash`. После установки настройку при желании можно отключить обратно: `winget settings --disable InstallerHashOverride`.)*
