library(readr)
library(dplyr)

transfers_transfermarkt <-  read.csv("~/Desktop/UNIMIB/DATA_SCIENCE/Data Man/PROGETTO DATA M/GROUP_PROJECT/FILE_F/transfermarkt_transfers_top_2025_pages1-20.csv", sep=";")
teams_top5_europe_season2024 <-  teams_top5_original <- read.csv("~/Desktop/UNIMIB/DATA_SCIENCE/Data Man/PROGETTO DATA M/GROUP_PROJECT/FILE_F/teams_top5_original.csv")

teams_n <- teams_top5_europe_season2024 %>%
  rename(team_name=team.name,team_id=team.id)%>%
  distinct(team_name, team_id) 

fromclubs_n <- transfers_transfermarkt%>%
  distinct(from_club) 

exact_matches <- fromclubs_n %>%
  inner_join(teams_n, by = c("from_club" = "team_name")) 


# squadre top5 che non vengono mai viste come from_club
unmatched_teamname <- teams_n %>%
  anti_join(fromclubs_n, by = c("team_name" = "from_club")) 

#cambio nomi delle squadre di teams a mano per farli combaciare con quelli dei trasferimenti


# File updated

teams     <- read_csv("~/Desktop/UNIMIB/DATA_SCIENCE/Data Man/PROGETTO DATA M/GROUP_PROJECT/FILE_F/TEAM_TOP5_external.csv", show_col_types = FALSE)

library(dplyr)

# mappa squadre con ID team + ID campionato + nome campionato
teams_map <- teams %>%
  select(team_name, team_id, league_name, league_id) %>%
  distinct()

transfers_out <- transfers_transfermarkt %>%
  # FROM club → team_id + league_name + league_id
  left_join(
    teams_map %>% rename(
      from_team_id_top5   = team_id,
      from_league_top5    = league_name,
      from_league_id_top5 = league_id
    ),
    by = c("from_club" = "team_name")
  ) %>%
  # TO club → team_id + league_name + league_id
  left_join(
    teams_map %>% rename(
      to_team_id_top5   = team_id,
      to_league_top5    = league_name,
      to_league_id_top5 = league_id
    ),
    by = c("to_club" = "team_name")
  ) %>%
  mutate(
    from_team_id_top5   = ifelse(is.na(from_team_id_top5), -1, from_team_id_top5),
    to_team_id_top5     = ifelse(is.na(to_team_id_top5), -1, to_team_id_top5),
    from_league_top5    = ifelse(is.na(from_league_top5), "External", from_league_top5),
    to_league_top5      = ifelse(is.na(to_league_top5), "External", to_league_top5),
    from_league_id_top5 = ifelse(is.na(from_league_id_top5), -1, from_league_id_top5),
    to_league_id_top5   = ifelse(is.na(to_league_id_top5), -1, to_league_id_top5)
  )

transfers_out <- transfers_out %>%
  rename(
    from_league_name    = from_league_top5,
    to_league_name      = to_league_top5,
    from_league_id = from_league_id_top5,
    to_league_id   = to_league_id_top5
  )



transfers_out <- transfers_out %>%
  mutate(
    from_in_top5 = from_league_id != -1,
    to_in_top5   = to_league_id   != -1
  )



transfers_out <- transfers_out %>%
  mutate(transfer_id = row_number()) %>%
  relocate(transfer_id, .before = everything())

transfers_out <- transfers_out%>%
  filter(!(from_team_id_top5 == -1 & to_team_id_top5 == -1))

# Salva, inserire la directory in cui salvare il file ed il nome del file
write_csv(transfers_out, "directory_TRANSFERS_IDS_finale.csv")
