TRUNCATE TABLE ad_analytics.campaign_kpi;

INSERT INTO ad_analytics.campaign_kpi
SELECT
    campaign_id,
    event_date,
    channel_id,
    impressions,
    clicks,
    conversions,
    spend,
    revenue,
    ifNull(toFloat64(clicks) / nullIf(toFloat64(impressions), 0), 0) AS ctr,
    ifNull(toFloat64(conversions) / nullIf(toFloat64(clicks), 0), 0) AS cvr,
    ifNull(toFloat64(spend) / nullIf(toFloat64(conversions), 0), 0) AS cpa,
    ifNull(toFloat64(revenue - spend) / nullIf(toFloat64(spend), 0), 0) AS roi
FROM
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
);
