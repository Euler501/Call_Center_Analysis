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
    -- Μεταφορά του *100.0 μπροστά και αλλαγή σε SatisfactionLevel
    ROUND(SUM(CASE WHEN SatisfactionLevel = 3 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Satisfaction_Rate_Percentage
FROM satisfaction_dataset
WHERE CustomerAge > (SELECT AVG(CustomerAge) FROM satisfaction_dataset)
GROUP BY IssueComplexity;