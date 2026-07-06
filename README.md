# Call Center Performance & Customer Experience (CX) Insights Analysis using SQL

# Business Overview
The project analyzes Customer Experience (CX) and performance data from a corporate Contact Center. The objective is to identify operational bottlenecks, analyze response and resolution time metrics, and understand the key drivers behind low Customer Satisfaction (CSAT) scores to provide actionable insights for business optimization.

# Key Insights & Analytical Queries
1. Impact of Issue Complexity on Customer Satisfaction
The analysis shows that Medium Complexity represents a major operational bottleneck. They exhibit the lowest satisfaction rate 7.23% compared to Low Complexity 38.07% and High Complexity 12.66% issues, while also requiring the longest handling times (Avg Response Time: 10.47, Avg Resolution Time: 16.0)

SELECT 
CASE 
WHEN IssueComplexity = 1 THEN 'Low Complexity'
WHEN IssueComplexity = 2 THEN 'Medium Complexity'
WHEN IssueComplexity = 3 THEN 'High Complexity'
ELSE 'Unknown'
END AS Complexity_Group,
COUNT(*) AS Total_Tickets,
ROUND(AVG(ResponseTime), 2) AS Avg_Response_Time,
ROUND(AVG(ResolutionTime), 2) AS Avg_Resolution_Time,
ROUND(AVG(AgentPoliteness), 2) AS Avg_Politeness,
ROUND(SUM(CASE WHEN SatisfactionLevel = 3 THEN 1 ELSE 0 END) *100.0 / COUNT(*),2) AS Satisfaction_Rate_Percentage
FROM satisfaction_dataset
GROUP BY IssueComplexity;




2. Identifying Extreme Resolution Delays using Window Functions
Using advanced window functions (DENSE_RANK()), I isolated the top 3 tickets with the longest resolution times within each satisfaction category (Satisfied, Neutral, Unsatisfied). From the analysis, we observe that some customers remained "Satisfied" despite waiting over 23-27 minutes time, indicating that high service quality (Agent Politeness) has been executed.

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


3. Demographic Analysis: CSAT Trends in Older Customer Segments
By leveraging a subquery, I isolated tickets from customers whose age is above the dataset's average. The analysis show that older segments have smaller tolerance for unresolved mid-tier issues, with their satisfaction rate for Medium Complexity dropping further to 5.49%, while showing higher-than-average satisfaction 43.18% for simpler, Low Complexity tasks.


SELECT 
CASE 
WHEN IssueComplexity = 1 THEN 'Low Complexity'
WHEN IssueComplexity = 2 THEN 'Medium Complexity'
WHEN IssueComplexity = 3 THEN 'High Complexity'
ELSE 'Unknown'
END AS Complexity_Group,
COUNT(*) AS Total_Tickets,
ROUND(AVG(ResponseTime), 2) AS Avg_Response_Time,
ROUND(AVG(ResolutionTime), 2) AS Avg_Resolution_Time,
ROUND(SUM(CASE WHEN SatisfactionLevel = 3 THEN 1 ELSE 0 END) *100.0/COUNT(*),2) AS Satisfaction_Rate_Percentage
FROM satisfaction_dataset
WHERE CustomerAge > (SELECT AVG(CustomerAge) FROM satisfaction_dataset)
GROUP BY IssueComplexity;





