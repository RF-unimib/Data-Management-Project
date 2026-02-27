// 04_research_questions.cypher
// Purpose: answer RQs with Cypher queries

// RQ1 – How are transfer movements distributed between the Top 5 leagues?

// RQ1.A League → League flows (Top5 only)
MATCH (tr:Transfer)-[:FROM_LEAGUE]->(fromL:League),
      (tr)-[:TO_LEAGUE]->(toL:League)
WHERE fromL.league_id <> -1 AND toL.league_id <> -1
RETURN fromL.league_name AS from_league,
       toL.league_name   AS to_league,
       count(tr)         AS n_transfers
ORDER BY n_transfers DESC;

// RQ1.B Intra vs Inter league (Top5 only)
MATCH (tr:Transfer)-[:FROM_LEAGUE]->(fromL:League),
      (tr)-[:TO_LEAGUE]->(toL:League)
WHERE fromL.league_id <> -1 AND toL.league_id <> -1
RETURN
  CASE WHEN fromL.league_id = toL.league_id THEN 'Intra-league' ELSE 'Inter-league' END AS transfer_type,
  count(tr) AS n_transfers;

// RQ2 – What patterns emerge in transfer fees and market values across leagues?

// RQ2.1 Transfer fees by destination league
MATCH (tr:Transfer)-[:TO_LEAGUE]->(l:League)
WHERE l.league_id <> -1 AND tr.transfer_fee_eur IS NOT NULL
RETURN l.league_name AS league,
       count(tr) AS n_with_fee,
       round(avg(tr.transfer_fee_eur), 0) AS avg_fee_eur,
       round(percentileCont(tr.transfer_fee_eur, 0.5), 0) AS median_fee_eur,
       round(percentileCont(tr.transfer_fee_eur, 0.9), 0) AS p90_fee_eur
ORDER BY avg_fee_eur DESC;

// RQ2.2 Market value by destination league
MATCH (tr:Transfer)-[:TO_LEAGUE]->(l:League)
WHERE l.league_id <> -1 AND tr.market_value_eur IS NOT NULL
RETURN l.league_name AS league,
       count(tr) AS n_with_mv,
       round(avg(tr.market_value_eur), 0) AS avg_mv_eur,
       round(percentileCont(tr.market_value_eur, 0.5), 0) AS median_mv_eur
ORDER BY avg_mv_eur DESC;

// RQ2.3 Fee / Market value ratio
MATCH (tr:Transfer)-[:TO_LEAGUE]->(l:League)
WHERE l.league_id <> -1
  AND tr.transfer_fee_eur IS NOT NULL
  AND tr.market_value_eur IS NOT NULL
  AND tr.market_value_eur > 0
WITH l, (tr.transfer_fee_eur / tr.market_value_eur) AS ratio
RETURN l.league_name AS league,
       count(*) AS n,
       round(avg(ratio), 3) AS avg_fee_to_mv_ratio,
       round(percentileCont(ratio, 0.5), 3) AS median_fee_to_mv_ratio
ORDER BY avg_fee_to_mv_ratio DESC;

// RQ3 – How do teams differ in transfer behaviour within a season?

// RQ3.1 Team activity (inbound, outbound, total) – Neo4j 5+ syntax
MATCH (t:Team)
WHERE t.team_id <> -1
CALL (t) {
  MATCH (tr:Transfer)-[:TO_TEAM]->(t)
  RETURN count(tr) AS inbound
}
CALL (t) {
  MATCH (tr:Transfer)-[:FROM_TEAM]->(t)
  RETURN count(tr) AS outbound
}
RETURN t.team_name AS team,
       inbound,
       outbound,
       (inbound + outbound) AS total_moves
ORDER BY total_moves DESC
LIMIT 15;

// RQ3.2 Spending vs receiving (fees only)
MATCH (t:Team)
WHERE t.team_id <> -1
CALL (t) {
  MATCH (tr:Transfer)-[:TO_TEAM]->(t)
  WHERE tr.transfer_fee_eur IS NOT NULL
  RETURN sum(tr.transfer_fee_eur) AS spent
}
CALL (t) {
  MATCH (tr:Transfer)-[:FROM_TEAM]->(t)
  WHERE tr.transfer_fee_eur IS NOT NULL
  RETURN sum(tr.transfer_fee_eur) AS received
}
RETURN t.team_name AS team,
       round(coalesce(spent,0),0) AS total_spent_eur,
       round(coalesce(received,0),0) AS total_received_eur,
       round(coalesce(received,0) - coalesce(spent,0),0) AS net_balance_eur
ORDER BY total_spent_eur DESC
LIMIT 15;

// RQ3.3 External dependence (counts)
MATCH (t:Team)
WHERE t.team_id <> -1
CALL (t) {
  MATCH (tr:Transfer)-[:TO_TEAM]->(t),
        (tr)-[:FROM_TEAM]->(:Team {team_id:-1})
  RETURN count(tr) AS inbound_from_external
}
CALL (t) {
  MATCH (tr:Transfer)-[:FROM_TEAM]->(t),
        (tr)-[:TO_TEAM]->(:Team {team_id:-1})
  RETURN count(tr) AS outbound_to_external
}
RETURN t.team_name AS team,
       inbound_from_external,
       outbound_to_external
ORDER BY inbound_from_external DESC
LIMIT 15;

// B1 — External share (executed)
MATCH (tr:Transfer)-[:FROM_TEAM]->(a:Team),
      (tr)-[:TO_TEAM]->(b:Team)
RETURN
  count(*) AS total_transfers,
  sum(CASE WHEN a.team_id = -1 OR b.team_id = -1 THEN 1 ELSE 0 END) AS transfers_with_external,
  round(100.0 * sum(CASE WHEN a.team_id = -1 OR b.team_id = -1 THEN 1 ELSE 0 END) / count(*), 1) AS pct_with_external;

// B2 — Top 10 fees (executed)
MATCH (p:Player)-[:INVOLVED_IN]->(tr:Transfer),
      (tr)-[:FROM_TEAM]->(f:Team),
      (tr)-[:TO_TEAM]->(t:Team),
      (tr)-[:TO_LEAGUE]->(l:League)
WHERE tr.transfer_fee_eur IS NOT NULL
RETURN
  p.player_name AS player,
  f.team_name   AS from_team,
  t.team_name   AS to_team,
  l.league_name AS to_league,
  tr.transfer_fee_eur AS fee_eur
ORDER BY fee_eur DESC
LIMIT 10;
