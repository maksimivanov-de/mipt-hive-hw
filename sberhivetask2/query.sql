USE ivanovmaks;

SELECT `date`, COUNT(1) AS visits
FROM Logs
GROUP BY `date`
ORDER BY visits DESC;
