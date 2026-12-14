USE ivanovmaks;

SET mapreduce.job.reduces=1;

CREATE TEMPORARY TABLE shuffled_visits AS
SELECT ip
FROM Logs
SORT BY rand(42);

WITH sampled_logs AS (
    SELECT ip, 5 AS target_percent, 505 AS sample_rows FROM shuffled_visits TABLESAMPLE (505 ROWS)
    UNION ALL
    SELECT ip, 10 AS target_percent, 1009 AS sample_rows FROM shuffled_visits TABLESAMPLE (1009 ROWS)
    UNION ALL
    SELECT ip, 25 AS target_percent, 2523 AS sample_rows FROM shuffled_visits TABLESAMPLE (2523 ROWS)
    UNION ALL
    SELECT ip, 50 AS target_percent, 5046 AS sample_rows FROM shuffled_visits TABLESAMPLE (5046 ROWS)
    UNION ALL
    SELECT ip, 75 AS target_percent, 7569 AS sample_rows FROM shuffled_visits TABLESAMPLE (7569 ROWS)
    UNION ALL
    SELECT ip, 100 AS target_percent, 10092 AS sample_rows FROM shuffled_visits
)
SELECT
    l.target_percent,
    l.sample_rows,
    ROUND(100.0 * l.sample_rows / 10092, 2) AS actual_percent,
    r.region,
    ROUND(SUM(IF(u.gender = 'male', u.user_count, 0)) * 10092 / l.sample_rows) AS male_visits,
    ROUND(SUM(IF(u.gender = 'female', u.user_count, 0)) * 10092 / l.sample_rows) AS female_visits
FROM sampled_logs l
JOIN (
    SELECT ip, gender, COUNT(1) AS user_count
    FROM Users
    GROUP BY ip, gender
) u ON l.ip = u.ip
JOIN IPRegions r ON l.ip = r.ip
WHERE r.region IN ('Tver Oblast', 'Voronezh Oblast')
GROUP BY l.target_percent, l.sample_rows, r.region;
