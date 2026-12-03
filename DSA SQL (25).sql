#Postgre SQL
WITH week_event_details as(
SELECT event_id,
contact_id,
event_type,
LAG(DATE_TRUNC('WEEK', event_date)) OVER(PARTITION BY contact_id ORDER BY event_date) AS previ_week,
DATE_TRUNC('WEEK', event_date) as event_week,
LEAD(DATE_TRUNC('WEEK', event_date)) OVER(PARTITION BY contact_id ORDER BY event_date) AS following_week,
DATE_TRUNC('WEEK', event_date) - LAG(DATE_TRUNC('WEEK', event_date)) OVER(PARTITION BY contact_id ORDER BY event_date) as prev_diff,
LEAD(DATE_TRUNC('WEEK', event_date)) OVER(PARTITION BY contact_id ORDER BY event_date) - DATE_TRUNC('WEEK', event_date) as follo_diff
FROM marketing_touches),

loyal_customer_record AS (SELECT t.event_id,
t.contact_id,
t.event_type,
t.prev_diff	,t.follo_diff,
c.email 
FROM week_event_details t 
INNER JOIN crm_contacts c 
ON t.contact_id = c.contact_id
WHERE prev_diff >= INTERVAL '7 DAY' AND follo_diff >= INTERVAL '7 DAY')

SELECT email FROM loyal_customer_record where contact_id IN (SELECT contact_id FROM marketing_touches
WHERE event_type = 'trial_request');

#OR

SELECT
    event_id,
    contact_id, 
    event_type, 
    DATE_TRUNC('week', event_date) AS current_week,
    LAG(DATE_TRUNC('week', event_date)) OVER (
      PARTITION BY contact_id 
      ORDER BY DATE_TRUNC('week', event_date)) AS lag_week,
    LEAD(DATE_TRUNC('week', event_date)) OVER (
      PARTITION BY contact_id 
      ORDER BY DATE_TRUNC('week', event_date)) AS lead_week
FROM marketing_touches)

SELECT DISTINCT contacts.email
FROM consecutive_events_cte AS events
INNER JOIN crm_contacts AS contacts
  ON events.contact_id = contacts.contact_id
WHERE events.lag_week = events.current_week - INTERVAL '1 week'
  OR events.lead_week = events.current_week + INTERVAL '1 week'
  AND events.contact_id IN (
    SELECT contact_id 
    FROM marketing_touches 
    WHERE event_type = 'trial_request'
  );