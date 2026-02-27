# ⚽ European Football Transfers – Graph Analysis (Neo4j)

## 📌 Project Overview

This project models and analyzes football transfers across the Top 5 European leagues using a graph database approach (Neo4j).

The objective is to represent players, teams, leagues, and transfers as interconnected entities in order to explore:

- Inter-league vs intra-league transfer flows  
- Player mobility patterns  
- League-to-league transfer dynamics  
- Network structure of European football transfers  

The graph-based model enables intuitive structural analysis and flexible querying through Cypher.

---

## 🧱 Data Model

The graph is structured as follows:

### Nodes
- `Player`
- `Transfer`
- `Team`
- `League`

### Relationships
- `(:Player)-[:INVOLVED_IN]->(:Transfer)`
- `(:Transfer)-[:FROM_TEAM]->(:Team)`
- `(:Transfer)-[:TO_TEAM]->(:Team)`
- `(:Transfer)-[:FROM_LEAGUE]->(:League)`
- `(:Transfer)-[:TO_LEAGUE]->(:League)`
- `(:Team)-[:PLAYS_IN]->(:League)`

---

## 📊 Data Validation (Sanity Checks)

Post-import validation confirms structural consistency:

- 501 `Transfer` nodes  
- 493 `Player` nodes  
- 99 `Team` nodes  
- 6 `League` nodes (Top 5 + External)

