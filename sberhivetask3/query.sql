USE ivanovmaks;

SELECT
    r.region,
    SUM(IF(u.gender = 'male', u.user_count, 0)) AS male_visits,
    SUM(IF(u.gender = 'female', u.user_count, 0)) AS female_visits
FROM Logs l
JOIN (
    SELECT ip, gender, COUNT(1) AS user_count
    FROM Users
    GROUP BY ip, gender
) u ON l.ip = u.ip
JOIN IPRegions r ON l.ip = r.ip
GROUP BY r.region;
