# XKeen UI Rework

Ультра-лёгкая и быстрая панель управления для [XKeen](https://github.com/jameszeroX/XKeen) — обёртки Xray-core / Mihomo (Clash Meta) для роутеров Keenetic. Один самодостаточный бинарь, минимум зависимостей, LAN-доступ через браузер.

Форк [zxc-rv/XKeen-UI](https://github.com/zxc-rv/XKeen-UI). Установка поверх оригинального XKeen UI мигрирует его настройки и заменяет его.

![preview](https://github.com/watereks/XKeen-UI-rework/blob/main/preview.gif?raw=true)

## Установка

Стабильная версия:

```sh
curl https://raw.githubusercontent.com/watereks/XKeen-UI-rework/main/setup.sh | sh
```

Бета (pre-release):

```sh
curl https://raw.githubusercontent.com/watereks/XKeen-UI-rework/main/setup.sh | sh -s -- --force-prerelease
```

Флаг `--allow-prerelease` выбирает самый свежий релиз, включая pre-release.

Скрипт интерактивный, предлагает меню:

1. Установить / переустановить
2. Обновить
3. Удалить

Архитектура определяется через `opkg print-architecture`.

## Доступ

После установки панель доступна по адресу `http://<router-ip>:1010`. Порт спрашивается при установке (по умолчанию **1010**), позже меняется в init-скрипте `/opt/etc/init.d/S99xkeen-ui-rework` через `ARGS="-p <PORT>"`.

Авторизация **по умолчанию выключена** — после установки панель открывается без пароля. Чтобы включить:

1. Открыть `Настройки` → переключатель `Авторизация`.
2. После включения панель предложит экран установки пароля.

Хеширование — Argon2. Защита от перебора: 5 неуспешных попыток → блокировка на 60 секунд. Сброс пароля из CLI: `xkeen-ui-rework reset-password`.

## Возможности

- Мониторинг и управление сервисом XKeen (start / stop / restart / status)
- Редактор конфигов с подсветкой, валидацией и форматированием (CodeMirror 6)
- Просмотр логов в реальном времени: авто-обновление, фильтрация, выбор таймзоны
- Переключение, установка и обновление ядер Xray и Mihomo (Clash Meta)
- Генератор outbound из подписочных ссылок (доступен также автономно: [Outbound Generator](https://watereks.github.io/XKeen-UI-rework/Outbound_Generator/))
- Сканер DAT-файлов (geoip / geosite) — ruleset inspector
- Полная реализация Clash API для Mihomo (HTTP + WebSocket, через TCP и Unix-сокет)
- Резервное копирование и восстановление конфигов
- Строгие чёрная и белая темы с быстрым переключением
- Live-график скорости загрузки и отдачи (Download/Upload) — только для Mihomo

## Поддерживаемые архитектуры

| Бинарь | Rust target | Применение |
|---|---|---|
| `xkeen-ui-rework-arm64-v8a` | `aarch64-unknown-linux-musl` | Keenetic ARM64 |
| `xkeen-ui-rework-mips32` | `mips-unknown-linux-musl` | Keenetic MIPS |
| `xkeen-ui-rework-mips32le` | `mipsel-unknown-linux-musl` | Keenetic MIPSEL |

| Команда | Описание |
|----------|----------|
| `create-init` | Создать init-скрипт |
| `start` | Запустить сервис (требуется init-скрипт) |
| `stop` | Остановить сервис (требуется init-скрипт) |
| `restart` | Перезапустить сервис (требуется init-скрипт) |
| `status` | Показать статус сервиса (требуется init-скрипт) |
| `reset-password` | Сбросить пароль и перезапустить сервис (требуется init-скрипт) |
| `setup` | Запустить установочный скрипт |

| Опция | Описание |
|--------|----------|
| `-p, --port <PORT>` | Запуск сервиса с указанием порта (по умолчанию: `1010`) |
| `-d, --debug` | Режим отладки |
| `-h, --help` | Показать список доступных команд|

## Пути в системе

| Путь | Назначение |
|---|---|
| `/opt/sbin/xkeen-ui-rework` | бинарь |
| `/opt/etc/init.d/S99xkeen-ui-rework` | init-скрипт |
| `/opt/etc/xkeen/xkeen-ui-rework.json` | конфиг панели |
| `/opt/var/log/xkeen-ui-rework.log` | лог панели |
| `/opt/backups` | бэкапы конфигураций |

## Ссылки

- [Руководство](Guide) — пошаговая настройка _(в разработке)_
- [FAQ](FAQ) — Часто задаваемые вопросы
- [Outbound Generator (web)](https://watereks.github.io/XKeen-UI-rework/Outbound_Generator/)
- [Релизы](https://github.com/watereks/XKeen-UI-rework/releases)
- [Issues](https://github.com/watereks/XKeen-UI-rework/issues)
