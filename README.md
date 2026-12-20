<div align="center">
  <img width="128" height="128" src="frontend/src/assets/favicon.png" alt="XKeen UI Rework">

<h1>XKeen UI Rework</h1>

<p>
  Легковесная панель управления сервисом <b>XKeen</b> для роутеров Keenetic/Netcraze
  <br>
    <a href="https://github.com/watereks/XKeen-UI-rework/wiki">Wiki (WIP)</a>
    ·
    <a href="https://github.com/watereks/XKeen-UI-rework/wiki/FAQ">FAQ</a>
</p>
  
![preview](preview.gif)

</div>
<br>  

> [!NOTE]
> XKeen UI Rework — форк [zxc-rv/XKeen-UI](https://github.com/zxc-rv/XKeen-UI). Установка поверх оригинального XKeen UI мигрирует его настройки и заменяет его.
  
## ✨ Особенности

- 🚀 Установка одной командой
- 📉 Низкое потребление ресурсов
- ⛔ Никаких зависимостей кроме XKeen
- ⚓️ Порт по умолчанию: 1010 (спрашивается при установке, меняется в `/opt/etc/init.d/S99xkeen-ui-rework`)
- 🎛️ Управление сервисом: `/opt/etc/init.d/S99xkeen-ui-rework start|restart|stop|status`

&nbsp;

## ⚙️ Функционал

- 📊 Мониторинг и управление сервисом XKeen
- 📝 Редактирование JSON/YAML файлов с валидацией, шаблонами и автокомплитами
- 📜 Просмотр логов с автообновлением, фильтрацией и настройкой часового пояса
- 🔀 Переключение/установка/обновление ядер Xray и Mihomo
- 🔗 Генерация подключений из ссылок (также доступно [отдельно по ссылке](https://watereks.github.io/XKeen-UI-rework/Outbound_Generator/))
- 🩻 Сканирование dat и mrs файлов
- ⚔️ Clash API реализация для Mihomo
- 👁️ Визуализация роутинга и аутбаундов Xray с проверкой работоспособности и быстрым переключением
- 🌓 Строгие чёрная и белая темы с быстрым переключением
- 📈 Live-график скорости загрузки и отдачи (Download/Upload) — только для Mihomo

&nbsp;

## ⚡️ Быстрый старт (установка/обновление/удаление)

### Cтабильная/Latest версия

```SH
curl https://raw.githubusercontent.com/watereks/XKeen-UI-rework/main/setup.sh | sh
```

### Бета/Pre-release версия

```SH
curl https://raw.githubusercontent.com/watereks/XKeen-UI-rework/main/setup.sh | sh -s -- --force-prerelease
```

<br>

## 🌐 Доступ извне

Панель разработана для работы в локальной сети. В случае необходимости использовать панель за пределами локальной сети рекомендуется использовать VPN протоколы, такие как SSTP или Wireguard.
Также поддерживается работа с KeenDNS, для этого нужно в веб-конфигураторе создать саб-домен с протоколом HTTP и портом панели. Обязательно используйте авторизацию и другие меры безопасности!
> [!CAUTION]
> Открытие доступа к панели из интернета без должных мер безопасности может привести к взлому роутера или утечке данных.
> За данные последствия автор проекта ответственность не несет.
<br>

## 🙏 Благодарности

- [**zxc-rv/XKeen-UI**](https://github.com/zxc-rv/XKeen-UI)  
- [**Skrill0/XKeen**](https://github.com/Skrill0/XKeen)  
- [**jameszeroX/XKeen**](https://github.com/jameszeroX/XKeen)  
- [**Anonym-tsk/nfqws-keenetic**](https://github.com/Anonym-tsk/nfqws-keenetic)
- [**Zephyruso/zashboard**](https://github.com/Zephyruso/zashboard)
