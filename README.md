# Happ / Mihomo routing

Общая политика для Happ и Mihomo, в том числе XKeen: выбранные сервисы и списки блокировок идут через VPN, остальное — напрямую.
Источники задаются в `sources.json`, категории и ручные исключения — в `happ-routing.json`. Одна сборка скачивает и проверяет списки, затем из одних данных создаёт геобазы Happ и четыре набора MRS для Mihomo.

## Подключение Happ

1. Скачайте [файл со ссылкой импорта](https://github.com/kemko/happ-routing/releases/latest/download/happ-import-link.txt), скопируйте из него строку `happ://routing/add/…` и импортируйте её в Happ как профиль маршрутизации.
2. Выберите профиль у нужной подписки, дождитесь загрузки геофайлов и переподключитесь.

Либо вставьте [готовый JSON](https://github.com/kemko/happ-routing/releases/latest/download/happ-routing.json) в [редактор Happ](https://routing.happ.su/ru) и импортируйте полученную ссылку.

Постоянные адреса баз:

```text
https://github.com/kemko/happ-routing/releases/latest/download/geosite.dat
https://github.com/kemko/happ-routing/releases/latest/download/geoip.dat
```

Если профиль использует адреса `raw.githubusercontent.com/kemko/happ-routing/release/`, один раз импортируйте новый профиль в ту же подписку и переподключитесь. Ветка `release` больше не обновляется. Импорт заменит одноимённый профиль, включая локальные изменения. В нём используются постоянные ссылки `geosite:routing-direct`, `geosite:routing-proxy`, `geoip:routing-direct`, `geoip:routing-proxy`. Ручные домены и выбранные категории разворачиваются внутрь этих наборов при сборке: после изменения их состава достаточно обновления геобаз, повторный импорт профиля не нужен. Настройки DNS и другие параметры самого профиля таким способом не обновляются.

## Подключение Mihomo / XKeen

В существующем конфиге замените целиком блоки `rule-providers` и `rules` содержимым [mihomo-rules.yaml](mihomo-rules.yaml). Готовая копия публикуется и в [последнем релизе](https://github.com/kemko/happ-routing/releases/latest/download/mihomo-rules.yaml). Сохраните локальные `proxies`, группу `Proxy`, DNS, порты и настройки XKeen. Учётные данные серверов не входят в общий экспорт.

Если четыре набора уже подключены из старой ветки, замените только их URL на адреса из фрагмента. Проверьте итоговый конфиг через `mihomo -t` с фактическими путями вашей установки, затем перезагрузите конфигурацию Mihomo.

Провайдеры обновляются раз в час (`interval: 3600`). Сначала проверяются прямые доменные исключения, затем домены VPN, затем прямые и проксируемые IP. Если ни одно правило не совпало, используется `DIRECT`. Параметра `no-resolve` нет: после доменных правил Mihomo может разрешить имя для проверки IP, что соответствует выбранному принципу Happ `IPIfNonMatch`.

Скачивание правил идёт через группу `Proxy`, чтобы блокировка GitHub у провайдера не мешала обновлениям. Группа должна работать независимо от этих правил; первый запуск требует доступного VPN. Политика общая, но DNS-ответы и время обновления на разных устройствах могут различаться.

| Набор | Happ | Mihomo |
| --- | --- | --- |
| Прямые домены | `geosite:routing-direct` | [direct-domains.mrs](https://github.com/kemko/happ-routing/releases/latest/download/direct-domains.mrs) |
| Домены VPN | `geosite:routing-proxy` | [proxy-domains.mrs](https://github.com/kemko/happ-routing/releases/latest/download/proxy-domains.mrs) |
| Прямые IP | `geoip:routing-direct` | [direct-ips.mrs](https://github.com/kemko/happ-routing/releases/latest/download/direct-ips.mrs) |
| IP VPN | `geoip:routing-proxy` | [proxy-ips.mrs](https://github.com/kemko/happ-routing/releases/latest/download/proxy-ips.mrs) |

## Состав

| Категории GeoSite | Источник |
| --- | --- |
| `ai`, `ai-cn`, `gemini`, `youtube`, `twitter`, `tiktok`, `telegram`, `cloudflare`, `kinopub`, `private` | Соответствующие категории MetaCubeX |
| `rkn-domains` | RussiaFancyLists: `blacklist/domains/full-sld.lst` |
| `foreign-geoblock` | RussiaFancyLists: `geoblock/full-sld.lst` |

| Категории GeoIP | Источник |
| --- | --- |
| `twitter`, `telegram`, `cloudflare`, `private` | Соответствующие категории MetaCubeX |
| `rkn-ip` | RussiaFancyLists: `blacklist/ipsets/full.lst` |

AI используется целиком, включая китайские сервисы. Все конкретные URL находятся в [sources.json](sources.json).

В исходном [happ-routing.json](https://github.com/kemko/happ-routing/blob/main/happ-routing.json) сохранены ручные исключения:

- `DirectSites`: `alib.ru`, Rutube (`rutube.ru`, `rutubelist.ru`, `rtbcdn.ru`, `rutube.sport` с поддоменами) и приватные домены. Прямые доменные исключения имеют приоритет над VPN IP-списками, в том числе над записями адресов Rutube в `rkn-ip`.
- `ProxySites`: категории и объединённые ручные домены из Happ и XKeen, включая отдельное прежнее правило `gvt1.com`.
- `DirectIp`: приватные адреса.
- `ProxyIp`: категории Twitter, Telegram, Cloudflare и РКН.

`domain:example.com` включает сам домен и поддомены; `full:example.com` — только точное имя. Старые исходные категории в геобазах сохраняются для совместимости, поэтому старые профили работают, но не получают новую общую политику до повторного импорта.

Поддерживается согласованный режим: `GlobalProxy: "false"`, `RouteOrder: "direct-proxy-block"`, `DomainStrategy: "IPIfNonMatch"`, пустые блокирующие списки и четыре непустых итоговых набора. Неизвестные категории, неподдерживаемые правила или изменение этого режима останавливают сборку, чтобы экспорты не расходились. Блокировка рекламы не включена.

## Обновление

GitHub Actions ежедневно в 03:17 UTC (06:17 по Москве) скачивает все списки заново, проверяет их, собирает базы и публикует [GitHub Release](https://github.com/kemko/happ-routing/releases/latest). Также есть ручной запуск **Actions → Update geodata → Run workflow** из `main`. Изменения источников, профиля и сборщика запускают сборку автоматически.

Каждая публикация создаёт отдельный релиз с тегом `geodata-<run_id>-<run_attempt>`. GitHub CLI загружает файлы в черновик и после успешной загрузки публикует его как Latest. Постоянные ссылки `releases/latest/download/<имя файла>` ведут на последнюю опубликованную сборку. Предыдущие версии доступны в [истории релизов](https://github.com/kemko/happ-routing/releases). В PR сборка проверяется без публикации.

Домены с DNS-меткой длиннее 63 байт или полным именем длиннее 253 байт пропускаются с предупреждением в логе: такие имена не могут использоваться в DNS. Остальные ошибки формата и списки без допустимых записей останавливают сборку.

В `sources.tar.gz` входят исходные списки, `sources.json`, лицензии и текстовые наборы `mihomo/*.txt`. Файл `manifest.json` содержит URL, количество записей и SHA-256 входных списков. Снимок общей политики доступен в `routing-policy.json`. Скачайте файлы релиза в один каталог и выполните `sha256sum -c SHA256SUMS` для проверки. MRS создаются командой `mihomo convert-ruleset`. Версия и SHA-256 конвертера закреплены в workflow.

Частота сборки и частота обновления в Happ различаются: согласно [документации Happ](https://github.com/HappDev/happ_su/blob/main/dev-docs/routing.md), клиент ограничивает обновление геофайлов. CI не меняет настройки уже установленного приложения.

Полный список РКН может сделать GeoSite большим. Списки `full-sld` используются как предоставлены источником: если в них попадает широкий доменный суффикс, он тоже пойдёт через VPN. Ручные прямые исключения имеют приоритет.

## Локальная сборка

Нужны Go версии из `go.mod`, Python 3 и `mihomo` в `PATH` (CI использует v1.19.33). В каталоге репозитория:

```sh
go test ./...
python3 -m unittest discover -s scripts
go run .
python3 scripts/profile.py
bash scripts/mihomo.sh
bash scripts/release.sh
```

Готовые файлы релиза появятся в `dist/release/`. Для изменения политики редактируйте только `happ-routing.json`, для изменения источников — только `sources.json`. Сгенерированные файлы и правила на клиентах вручную не синхронизируются. В CI также проверяются преобразование MRS туда и обратно, готовый фрагмент Mihomo с локальными наборами и контрольные суммы.

## Источники и лицензии

- [MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat) — GPL-3.0.
- [Noktomezo/RussiaFancyLists](https://github.com/Noktomezo/RussiaFancyLists) — MIT.

Копии лицензий и уведомлений находятся в [LICENSE](LICENSE), [NOTICE](NOTICE) и `licenses/`. Код и объединённые данные распространяются под GPL-3.0; исходные данные сохраняют уведомления их авторов.
