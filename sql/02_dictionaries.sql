INSERT INTO ad_analytics.channels (channel_id, channel_name, channel_type)
SELECT toUInt32(1), 'Яндекс Директ', 'поиск'
UNION ALL
SELECT toUInt32(2), 'VK Реклама', 'соцсеть'
UNION ALL
SELECT toUInt32(3), 'Telegram Ads', 'мессенджер'
UNION ALL
SELECT toUInt32(4), 'myTarget', 'медиасеть';

INSERT INTO ad_analytics.campaigns
    (campaign_id, campaign_name, channel_id, start_date, end_date, daily_budget, target_audience)
SELECT
    toUInt32(1),
    'Директ — бренд',
    toUInt32(1),
    today() - 30,
    today() + 30,
    toDecimal64(500, 2),
    'все 18-45'
UNION ALL
SELECT
    toUInt32(2),
    'Директ — категории',
    toUInt32(1),
    today() - 30,
    today() + 30,
    toDecimal64(400, 2),
    'автолюбители'
UNION ALL
SELECT
    toUInt32(3),
    'VK — ретаргетинг',
    toUInt32(2),
    today() - 30,
    today() + 30,
    toDecimal64(200, 2),
    'покупатели за 30 дней'
UNION ALL
SELECT
    toUInt32(4),
    'Telegram — лиды',
    toUInt32(3),
    today() - 30,
    today() + 30,
    toDecimal64(150, 2),
    'предприниматели'
UNION ALL
SELECT
    toUInt32(5),
    'myTarget — охват',
    toUInt32(4),
    today() - 30,
    today() + 30,
    toDecimal64(40, 2),
    'родители 25-40'
UNION ALL
SELECT
    toUInt32(6),
    'myTarget — акции',
    toUInt32(4),
    today() - 30,
    today() + 30,
    toDecimal64(80, 2),
    'семьи с детьми';
