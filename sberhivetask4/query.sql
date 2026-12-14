USE ivanovmaks;

ADD FILE change_domain.sed;

SELECT TRANSFORM (
    ip,
    `date`,
    request,
    page_size,
    response,
    split(browser, '\\s+')[0]
)
USING 'sed -E -f change_domain.sed'
AS (
    ip STRING,
    `date` INT,
    request STRING,
    page_size INT,
    response INT,
    browser STRING
)
FROM Logs
LIMIT 10;
