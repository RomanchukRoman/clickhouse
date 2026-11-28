-- 1. Пять кампаний с лучшим ROI за последние 7 дней
SELECT
    k.campaign_id,
    c.campaign_name,
    sum(k.spend) AS spend,
    sum(k.revenue) AS revenue,
    ifNull(toFloat64(sum(k.revenue) - sum(k.spend)) / nullIf(toFloat64(sum(k.spend)), 0), 0) AS roi
FROM ad_analytics.campaign_kpi AS k
INNER JOIN ad_analytics.campaigns AS c ON k.campaign_id = c.campaign_id
WHERE k.event_date >= today() - 6
GROUP BY
    k.campaign_id,
    c.campaign_name
ORDER BY roi DESC
LIMIT 5;

-- 2. Пять каналов с лучшим CPA
SELECT
    k.channel_id,
    ch.channel_name,
    sum(k.spend) AS spend,
    sum(k.conversions) AS conversions,
    ifNull(toFloat64(sum(k.spend)) / nullIf(toFloat64(sum(k.conversions)), 0), 0) AS cpa
FROM ad_analytics.campaign_kpi AS k
INNER JOIN ad_analytics.channels AS ch ON k.channel_id = ch.channel_id
GROUP BY
    k.channel_id,
    ch.channel_name
HAVING sum(k.conversions) > 0
ORDER BY cpa ASC
LIMIT 5;

-- 3. Кампании с CTR ниже 1%
SELECT
    k.campaign_id,
    c.campaign_name,
    sum(k.impressions) AS impressions,
    sum(k.clicks) AS clicks,
    ifNull(toFloat64(sum(k.clicks)) / nullIf(toFloat64(sum(k.impressions)), 0), 0) AS ctr
FROM ad_analytics.campaign_kpi AS k
INNER JOIN ad_analytics.campaigns AS c ON k.campaign_id = c.campaign_id
GROUP BY
    k.campaign_id,
    c.campaign_name
HAVING ctr < 0.01
ORDER BY ctr;

-- 4. Расходы и доходы по дням для кампании «myTarget — охват»
SELECT
    k.event_date,
    c.campaign_name,
    sum(k.spend) AS spend,
    sum(k.revenue) AS revenue
FROM ad_analytics.campaign_kpi AS k
INNER JOIN ad_analytics.campaigns AS c ON k.campaign_id = c.campaign_id
WHERE k.campaign_id = 5
GROUP BY
    k.event_date,
    c.campaign_name
ORDER BY k.event_date;

-- 5. Факт расходов и дневной бюджет
SELECT
    k.campaign_id,
    c.campaign_name,
    k.event_date,
    sum(k.spend) AS spend,
    any(c.daily_budget) AS daily_budget,
    sum(k.spend) - any(c.daily_budget) AS over_budget
FROM ad_analytics.campaign_kpi AS k
INNER JOIN ad_analytics.campaigns AS c ON k.campaign_id = c.campaign_id
GROUP BY
    k.campaign_id,
    c.campaign_name,
    k.event_date
ORDER BY
    k.campaign_id,
    k.event_date;
