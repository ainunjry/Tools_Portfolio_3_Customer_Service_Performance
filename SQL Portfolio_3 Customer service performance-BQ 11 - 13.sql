# Which query types had the highest unresolved interaction rates for AI and human agents?
# Business question no.11

WITH q_type AS(
SELECT
query_type,
interaction_id,
(COUNT(CASE WHEN handled_by = 'AI Chatbot' AND resolution_status = 'Resolved' THEN interaction_id END))/10000 AS Resolved_by_AI,
(COUNT(CASE WHEN handled_by = 'AI Chatbot' AND `resolution_status`IN ('Pending','Escalated') THEN `interaction_id` END))/10000 AS Unresolved_by_AI,
(COUNT(CASE WHEN handled_by ='AI Chatbot' THEN interaction_id END))/10000 AS Handled_by_AI,
(COUNT(CASE WHEN handled_by = 'Human Agent' AND `resolution_status`IN ('Resolved') THEN `interaction_id` END))/10000 AS Resolved_by_Human,
(COUNT(CASE WHEN handled_by = 'Human Agent' AND `resolution_status`IN ('Pending','Escalated') THEN `interaction_id` END))/10000 AS Unresolved_by_Human,
(COUNT(CASE WHEN handled_by ='Human Agent' THEN interaction_id END))/10000 AS Handled_by_Human
FROM service
GROUP BY `query_type`
),

percentage AS(
SELECT
interaction_id,
ROUND((Resolved_by_AI * 100),1) AS Of_Resolved_by_AI,
ROUND((Unresolved_by_AI * 100),1) AS Of_Unresolved_by_AI,
ROUND((Handled_by_AI * 100),1) AS Of_Interaction_by_AI,
ROUND((Resolved_by_Human * 100),1) AS Of_Resolved_by_Human,
ROUND((Unresolved_by_Human * 100),1) AS Of_Unresolved_by_Human,
ROUND((Handled_by_Human * 100),1) AS Of_Interaction_by_Human
FROM q_type
)
    
SELECT
query_type,
b.Of_Resolved_by_AI,
b.Of_Unresolved_by_AI,   
b.Of_Interaction_by_AI,
b.Of_Resolved_by_Human,
b.Of_Unresolved_by_Human,    
b.Of_Interaction_by_Human
FROM q_type a JOIN percentage b ON a.interaction_id = b.interaction_id
GROUP BY a.query_type
ORDER BY b.Of_Interaction_by_Human DESC;



# Business question no.12
# Did lower interaction costs correspond to higher resolution rates?

WITH cost AS(	
SELECT	
    interaction_id,	
    COUNT(interaction_id) Of_interactions,	
    resolution_status,	
  CASE	
      WHEN handled_by ='AI Chatbot' AND resolution_status = 'Resolved' THEN 'Resolved by AI'	
      WHEN handled_by ='Human Agent' AND resolution_status = 'Resolved' THEN 'Resolved by Human'	
      ELSE 'Unresolved by AI & Human'	
   END AS Interaction_handled_by,	
   interaction_cost_usd	
FROM service	
GROUP BY Interaction_handled_by	
),	
res AS(	
SELECT	
    interaction_id,	
    Of_interactions/10000 AS rate	
FROM cost	
)	
	
SELECT	
a.Interaction_handled_by,	
a.Of_interactions,	
ROUND((b.rate * 100),0) AS Resolution_rate,	
a.interaction_cost_usd	
FROM cost a JOIN res b ON a.interaction_id = b.interaction_id	
GROUP BY a.Interaction_handled_by	
ORDER BY Resolution_rate DESC;	


# Business question no. 13
# How much response-time-in-minutes growth  that taken  by AI chatbot or human agent month over month?

# Query -1 : AI Chatbot


WITH month1 AS(	
SELECT	
  interaction_id,	
  ROUND(AVG(response_time_min),2) AS response_time_min_AI,	
  handled_by,	
  CASE	
     WHEN MONTH(timestamp) = 1 THEN 1	
     WHEN MONTH(timestamp) = 2 THEN 2	
     WHEN MONTH(timestamp) = 3 THEN 3	
     WHEN MONTH(timestamp) = 4 THEN 4	
     WHEN MONTH(timestamp) = 5 THEN 5	
     ELSE 6	
     END AS Month	
FROM service	
WHERE handled_by = 'AI Chatbot'	
GROUP BY Month	
),	
CTE AS(	
SELECT	
    interaction_id,	
    Month,	
    ROUND(LAG(response_time_min_AI) OVER(ORDER BY Month),2) AS prev_response_time_AI	
FROM month1	
)	
	
SELECT	
a.Month,	
a.response_time_min_AI,	
b.prev_response_time_AI,	
a.response_time_min_AI - b.prev_response_time_AI AS response_time_by_AI_diff	
FROM Month1 a JOIN CTE b ON a.interaction_id = b.interaction_id	
ORDER BY a.Month ASC;	


# Query -2: Human agent

WITH month1 AS(	
SELECT	
  interaction_id,	
  ROUND(AVG(response_time_min),2) AS response_time_min_human,	
  handled_by,	
  CASE	
     WHEN MONTH(timestamp) = 1 THEN 1	
     WHEN MONTH(timestamp) = 2 THEN 2	
     WHEN MONTH(timestamp) = 3 THEN 3	
     WHEN MONTH(timestamp) = 4 THEN 4	
     WHEN MONTH(timestamp) = 5 THEN 5	
     ELSE 6	
     END AS Month	
FROM service	
WHERE handled_by = 'Human agent'	
GROUP BY Month	
),	
CTE AS(	
SELECT	
    interaction_id,	
    Month,	
    ROUND(LAG(response_time_min_human) OVER(ORDER BY Month),2) AS prev_response_time_human	
FROM month1	
)	
	
SELECT	
a.Month,	
a.response_time_min_human,	
b.prev_response_time_human,	
a.response_time_min_human - b.prev_response_time_human AS response_time_by_human_diff	
FROM Month1 a JOIN CTE b ON a.interaction_id = b.interaction_id	
ORDER BY a.Month ASC;	



