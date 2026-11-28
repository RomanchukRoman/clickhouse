# Хранилище рекламных кампаний

База `ad_analytics` в ClickHouse. Каналы и кампании задают справочник. События копятся как есть, сводка считает показатели на каждый день.

```mermaid
flowchart LR
    channels[Каналы]
    campaigns[Кампании]
    events[События]
    kpi[Сводка по дню]
    reports[Отчёты]

    channels --> campaigns
    channels --> events
    campaigns --> events
    events --> kpi
    kpi --> reports
    campaigns --> reports
```

| Таблица | Что хранит |
| --- | --- |
| `channels` | 4 канала |
| `campaigns` | 6 кампаний, у каждой свой канал и дневной бюджет |
| `raw_ads_events` | 10 000 событий: показ, клик, конверсия |
| `campaign_kpi` | одна строка на кампанию, день и канал: показы, клики, конверсии, расход, доход, CTR, CVR, CPA, ROI |

События и сводка лежат в MergeTree, разбиты по месяцу и удаляются через 12 месяцев. Каналы и кампании — короткие списки без срока удаления.

## Как поднять заново

Из папки проекта:

```bash
docker start clickhouse-server
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/00_reset.sql
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/01_schema.sql
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/02_dictionaries.sql
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/03_events.sql
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/04_etl.sql
```

Если контейнера ещё нет:

```bash
docker run -d --name clickhouse-server -p 8123:8123 -p 9000:9000 yandex/clickhouse-server:latest
```

Отчёты и проверка:

```bash
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/05_reports.sql
docker exec -i clickhouse-server clickhouse-client --multiquery < sql/06_checks.sql
```

Пояснение к движку, сортировке и формулам — в [report/REPORT.md](report/REPORT.md).
