SELECT count() FROM ad_analytics.channels;
SELECT count() FROM ad_analytics.campaigns;
SELECT count() FROM ad_analytics.raw_ads_events;

SELECT
    event_type,
    count()
FROM ad_analytics.raw_ads_events
GROUP BY event_type
ORDER BY event_type;

SELECT
    uniqExact(device) AS devices,
    uniqExact(country) AS countries
FROM ad_analytics.raw_ads_events;

SELECT *
FROM ad_analytics.campaign_kpi
LIMIT 10;

SELECT
    k.campaign_id,
    k.event_date,
    k.channel_id,
    k.impressions,
    r.impressions AS raw_impressions,
    k.clicks,
    r.clicks AS raw_clicks,
    k.conversions,
    r.conversions AS raw_conversions,
    k.spend,
    r.spend AS raw_spend,
    k.revenue,
    r.revenue AS raw_revenue
FROM ad_analytics.campaign_kpi AS k
INNER JOIN
(
    SELECT
        campaign_id,
        event_date,
        channel_id,
        countIf(event_type = 'impression') AS impressions,
        countIf(event_type = 'click') AS clicks,
        countIf(event_type = 'conversion') AS conversions,
        sum(cost) AS spend,
        sum(revenue) AS revenue
    FROM ad_analytics.raw_ads_events
    GROUP BY
        campaign_id,
        event_date,
        channel_id
) AS r
    ON k.campaign_id = r.campaign_id
   AND k.event_date = r.event_date
   AND k.channel_id = r.channel_id
WHERE
    k.impressions != r.impressions
    OR k.clicks != r.clicks
    OR k.conversions != r.conversions
    OR k.spend != r.spend
    OR k.revenue != r.revenue;

SELECT
    k.campaign_id,
    k.event_date,
    k.channel_id,
    k.impressions,
    r.impressions AS raw_impressions,
    k.clicks,
    r.clicks AS raw_clicks,
    k.conversions,
    r.conversions AS raw_conversions,
    k.spend,
    r.spend AS raw_spend,
    k.revenue,
    r.revenue AS raw_revenue
FROM ad_analytics.campaign_kpi AS k
INNER JOIN
(
    SELECT
        campaign_id,
        event_date,
        channel_id,
        countIf(event_type = 'impression') AS impressions,
        countIf(event_type = 'click') AS clicks,
        countIf(event_type = 'conversion') AS conversions,
        sum(cost) AS spend,
        sum(revenue) AS revenue
    FROM ad_analytics.raw_ads_events
    GROUP BY
        campaign_id,
        event_date,
        channel_id
) AS r
    ON k.campaign_id = r.campaign_id
   AND k.event_date = r.event_date
   AND k.channel_id = r.channel_id
ORDER BY
    k.campaign_id,
    k.event_date,
    k.channel_id
LIMIT 5;

SELECT
    table,
    partition,
    rows,
    bytes_on_disk
FROM system.parts
WHERE database = 'ad_analytics'
  AND active
ORDER BY
    table,
    partition;
