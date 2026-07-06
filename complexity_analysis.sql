WITH RankedTickets AS (
SELECT
SatisfactionLabel,
CustomerAge,
ResolutionTime,
IssueComplexity,
DENSE_RANK() OVER (
PARTITION BY SatisfactionLabel
ORDER BY ResolutionTime DESC
) AS rank_by_time
FROM satisfaction_dataset
)
SELECT 
SatisfactionLabel,
CustomerAge,
IssueComplexity,
ROUND(ResolutionTime, 2) AS Max_Resolution_Time
FROM RankedTickets
WHERE rank_by_time<=3;


