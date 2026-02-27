// 02_import_build_graph.cypher
// Input files (Neo4j import folder):
// - file:///TEAM_TOP5_external.csv
// - file:///TRANSFER_IDS_finale.csv

// 4.2 Load leagues & teams + PLAYS_IN
LOAD CSV WITH HEADERS FROM 'file:///TEAM_TOP5_external.csv' AS row
WITH row
WHERE row.league_id IS NOT NULL AND row.league_id <> ''
  AND row.team_id IS NOT NULL AND row.team_id <> ''

MERGE (l:League {league_id: toInteger(row.league_id)})
  ON CREATE SET l.league_name = row.league_name
  ON MATCH  SET l.league_name = coalesce(l.league_name, row.league_name)

MERGE (t:Team {team_id: toInteger(row.team_id)})
  ON CREATE SET t.team_name = row.team_name
  ON MATCH  SET t.team_name = coalesce(t.team_name, row.team_name)

MERGE (t)-[:PLAYS_IN]->(l);

// 4.3 Create transfers + attach leagues
// Create Transfer nodes (core attributes)
LOAD CSV WITH HEADERS FROM 'file:///TRANSFER_IDS_finale.csv' AS row
WITH row
WHERE row.transfer_id IS NOT NULL AND row.transfer_id <> ''

MERGE (tr:Transfer {transfer_id: row.transfer_id})
SET tr.season       = row.season,
    tr.from_in_top5 = (toLower(row.from_in_top5) = 'true'),
    tr.to_in_top5   = (toLower(row.to_in_top5)   = 'true');

// Link Transfer to leagues
LOAD CSV WITH HEADERS FROM 'file:///TRANSFER_IDS_finale.csv' AS row
WITH row
WHERE row.transfer_id IS NOT NULL AND row.transfer_id <> ''

MATCH (tr:Transfer {transfer_id: row.transfer_id})
MATCH (fromL:League {league_id: toInteger(row.from_league_id)})
MATCH (toL:League   {league_id: toInteger(row.to_league_id)})
MERGE (tr)-[:FROM_LEAGUE]->(fromL)
MERGE (tr)-[:TO_LEAGUE]->(toL);

// 4.4 Attach teams (Top5 IDs or External Team)
LOAD CSV WITH HEADERS FROM 'file:///TRANSFER_IDS_finale.csv' AS row
WITH row
WHERE row.transfer_id IS NOT NULL AND row.transfer_id <> ''

WITH row,
     CASE WHEN row.from_team_id_top5 IS NULL OR trim(row.from_team_id_top5) = ''
          THEN -1 ELSE toInteger(trim(row.from_team_id_top5)) END AS fromTeamId,
     CASE WHEN row.to_team_id_top5 IS NULL OR trim(row.to_team_id_top5) = ''
          THEN -1 ELSE toInteger(trim(row.to_team_id_top5)) END AS toTeamId

MATCH (tr:Transfer {transfer_id: row.transfer_id})
MATCH (fromT:Team {team_id: fromTeamId})
MATCH (toT:Team   {team_id: toTeamId})
MERGE (tr)-[:FROM_TEAM]->(fromT)
MERGE (tr)-[:TO_TEAM]->(toT);

// 4.5 Add economic attributes (EUR)
LOAD CSV WITH HEADERS FROM 'file:///TRANSFER_IDS_finale.csv' AS row
WITH row
WHERE row.transfer_id IS NOT NULL AND trim(row.transfer_id) <> ''

MATCH (tr:Transfer {transfer_id: trim(row.transfer_id)})
SET tr.transfer_fee_eur = CASE
    WHEN row.transfer_fee_eur IS NULL OR trim(row.transfer_fee_eur) = '' THEN NULL
    ELSE toFloat(trim(row.transfer_fee_eur))
END,
tr.market_value_eur = CASE
    WHEN row.market_value_eur IS NULL OR trim(row.market_value_eur) = '' THEN NULL
    ELSE toFloat(trim(row.market_value_eur))
END;

// 4.6 Create Players (by name) + link to transfers

LOAD CSV WITH HEADERS FROM 'file:///TRANSFER_IDS_finale.csv' AS row
WITH row
WHERE row.transfer_id IS NOT NULL AND trim(row.transfer_id) <> ''
  AND row.player_name IS NOT NULL AND trim(row.player_name) <> ''

MERGE (p:Player {player_name: trim(row.player_name)})
WITH row, p
MATCH (tr:Transfer {transfer_id: trim(row.transfer_id)})
MERGE (p)-[:INVOLVED_IN]->(tr);
