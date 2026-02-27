// 03_sanity_checks_and_visualization.cypher
// Purpose: validate graph + provide small visualization samples

// SC1 — Node counts by label
MATCH (n)
RETURN labels(n) AS label, count(*) AS n
ORDER BY n DESC;

// SC2 — Relationship counts by type
MATCH ()-[r]->()
RETURN type(r) AS rel_type, count(*) AS n
ORDER BY n DESC;

// SC3 — Check External nodes exist
MATCH (l:League {league_id:-1}) RETURN l;
MATCH (t:Team {team_id:-1}) RETURN t;

// SC4 — Missing links check (executed)
MATCH (tr:Transfer)
RETURN
  sum(CASE WHEN exists((tr)-[:FROM_TEAM]->()) THEN 0 ELSE 1 END) AS missing_from_team,
  sum(CASE WHEN exists((tr)-[:TO_TEAM]->()) THEN 0 ELSE 1 END) AS missing_to_team,
  sum(CASE WHEN exists((tr)-[:FROM_LEAGUE]->()) THEN 0 ELSE 1 END) AS missing_from_league,
  sum(CASE WHEN exists((tr)-[:TO_LEAGUE]->()) THEN 0 ELSE 1 END) AS missing_to_league;

// 4.7 Visualization helpers

// Draw Player → Transfer
MATCH (p:Player)-[r:INVOLVED_IN]->(tr:Transfer)
RETURN p, r, tr
LIMIT 30;

// Draw Player → Transfer → Teams
MATCH (p:Player)-[r:INVOLVED_IN]->(tr:Transfer)-[r2:FROM_TEAM]->(f:Team),
      (tr)-[r3:TO_TEAM]->(t:Team)
RETURN p, r, tr, r2, f, r3, t
LIMIT 50;
