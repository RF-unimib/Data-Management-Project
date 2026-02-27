// 01_constraints_and_indexes.cypher
// Purpose: enforce uniqueness + speed up queries

CREATE CONSTRAINT league_id_unique IF NOT EXISTS
FOR (l:League) REQUIRE l.league_id IS UNIQUE;

CREATE CONSTRAINT team_id_unique IF NOT EXISTS
FOR (t:Team) REQUIRE t.team_id IS UNIQUE;

CREATE CONSTRAINT transfer_id_unique IF NOT EXISTS
FOR (tr:Transfer) REQUIRE tr.transfer_id IS UNIQUE;

CREATE CONSTRAINT player_name_unique IF NOT EXISTS
FOR (p:Player) REQUIRE p.player_name IS UNIQUE;

CREATE INDEX league_name_idx IF NOT EXISTS
FOR (l:League) ON (l.league_name);

CREATE INDEX team_name_idx IF NOT EXISTS
FOR (t:Team) ON (t.team_name);

CREATE INDEX transfer_season_idx IF NOT EXISTS
FOR (tr:Transfer) ON (tr.season);

CREATE INDEX transfer_fee_idx IF NOT EXISTS
FOR (tr:Transfer) ON (tr.transfer_fee_eur);
