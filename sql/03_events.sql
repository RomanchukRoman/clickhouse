INSERT INTO ad_analytics.raw_ads_events
    (event_id, event_date, campaign_id, channel_id, event_type, cost, revenue, device, country)
SELECT
    generateUUIDv4() AS event_id,
    today() - toIntervalDay(k.day_offset) AS event_date,
    k.campaign_id,
    k.channel_id,
    k.event_type,
    multiIf(
        k.event_type = 'impression',
            CAST((toDecimal64(8, 2) + toDecimal64(k.n % 5, 2) * toDecimal64(2, 2)) / toDecimal64(100, 2) AS Decimal(12, 2)),
        k.event_type = 'click',
            CAST((toDecimal64(150, 2) + toDecimal64(k.n % 4, 2) * toDecimal64(50, 2)) / toDecimal64(100, 2) AS Decimal(12, 2)),
        CAST((toDecimal64(100, 2) + toDecimal64(k.n % 3, 2) * toDecimal64(50, 2)) / toDecimal64(100, 2) AS Decimal(12, 2))
    ) AS cost,
    if(
        k.event_type = 'conversion',
        CAST(toDecimal64(25, 2) + toDecimal64(k.n % 10, 2) * toDecimal64(5, 2) AS Decimal(12, 2)),
        CAST(0 AS Decimal(12, 2))
    ) AS revenue,
    arrayElement(['mobile', 'desktop', 'tablet'], (k.n % 3) + 1) AS device,
    arrayElement(['RU', 'KZ', 'DE', 'US'], (k.n % 4) + 1) AS country
FROM
(
    SELECT
        number AS n,
        toUInt16(number % 14) AS day_offset,
        toUInt32((number % 6) + 1) AS campaign_id,
        multiIf(
            (number % 6) + 1 IN (1, 2), toUInt32(1),
            (number % 6) + 1 = 3, toUInt32(2),
            (number % 6) + 1 = 4, toUInt32(3),
            toUInt32(4)
        ) AS channel_id,
        multiIf(
            (number % 6) + 1 = 1 AND intDiv(number, 6) % 700 = 1, 'click',
            (number % 6) + 1 = 1 AND intDiv(number, 6) % 700 = 2, 'conversion',
            (number % 6) + 1 = 1, 'impression',
            (number % 6) + 1 = 2 AND intDiv(number, 6) % 500 = 1, 'click',
            (number % 6) + 1 = 2 AND intDiv(number, 6) % 500 = 2, 'conversion',
            (number % 6) + 1 = 2, 'impression',
            (number % 6) + 1 = 3 AND intDiv(number, 6) % 12 = 0, 'click',
            (number % 6) + 1 = 3 AND intDiv(number, 6) % 60 = 1, 'conversion',
            (number % 6) + 1 = 3, 'impression',
            (number % 6) + 1 = 4 AND intDiv(number, 6) % 20 = 0, 'click',
            (number % 6) + 1 = 4 AND intDiv(number, 6) % 100 = 1, 'conversion',
            (number % 6) + 1 = 4, 'impression',
            (number % 6) + 1 = 5 AND intDiv(number, 6) % 8 = 0, 'click',
            (number % 6) + 1 = 5 AND intDiv(number, 6) % 40 = 1, 'conversion',
            (number % 6) + 1 = 5, 'impression',
            intDiv(number, 6) % 25 = 0, 'click',
            intDiv(number, 6) % 120 = 1, 'conversion',
            'impression'
        ) AS event_type
    FROM numbers(10000)
) AS k;
