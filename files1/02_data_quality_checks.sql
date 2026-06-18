-- ============================================================
-- DATA QUALITY CHECKS — FIFA WORLD CUP
-- ============================================================

-- 1. Null values in RESULTS
SELECT
    COUNT(*) AS total_rows,
    COUNT_IF(DATE IS NULL)       AS null_date,
    COUNT_IF(HOME_TEAM IS NULL)  AS null_home_team,
    COUNT_IF(AWAY_TEAM IS NULL)  AS null_away_team,
    COUNT_IF(HOME_SCORE IS NULL) AS null_home_score,
    COUNT_IF(AWAY_SCORE IS NULL) AS null_away_score,
    COUNT_IF(TOURNAMENT IS NULL) AS null_tournament,
    COUNT_IF(CITY IS NULL)       AS null_city,
    COUNT_IF(COUNTRY IS NULL)    AS null_country,
    COUNT_IF(NEUTRAL IS NULL)    AS null_neutral
FROM FIFA_WORLD_CUP.PUBLIC.RESULTS;

-- 2. Null values in GOALSCORERS
SELECT
    COUNT(*) AS total_rows,
    COUNT_IF(DATE IS NULL)      AS null_date,
    COUNT_IF(HOME_TEAM IS NULL) AS null_home_team,
    COUNT_IF(AWAY_TEAM IS NULL) AS null_away_team,
    COUNT_IF(TEAM IS NULL)      AS null_team,
    COUNT_IF(SCORER IS NULL)    AS null_scorer,
    COUNT_IF(MINUTE IS NULL)    AS null_minute,
    COUNT_IF(OWN_GOAL IS NULL)  AS null_own_goal,
    COUNT_IF(PENALTY IS NULL)   AS null_penalty
FROM FIFA_WORLD_CUP.PUBLIC.GOALSCORERS;

-- 3. Duplicate matches
SELECT DATE, HOME_TEAM, AWAY_TEAM, COUNT(*) AS occurrences
FROM FIFA_WORLD_CUP.PUBLIC.RESULTS
GROUP BY DATE, HOME_TEAM, AWAY_TEAM
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- 4. Referential integrity: goals without matching match
SELECT COUNT(*) AS orphan_goals
FROM FIFA_WORLD_CUP.PUBLIC.GOALSCORERS g
LEFT JOIN FIFA_WORLD_CUP.PUBLIC.RESULTS r
    ON g.DATE = r.DATE
    AND g.HOME_TEAM = r.HOME_TEAM
    AND g.AWAY_TEAM = r.AWAY_TEAM
WHERE r.DATE IS NULL;

-- 5. Score consistency: gols registrados vs placar na tabela
WITH goal_counts AS (
    SELECT
        DATE, HOME_TEAM, AWAY_TEAM,
        COUNT_IF(TEAM = HOME_TEAM AND OWN_GOAL = FALSE)
            + COUNT_IF(TEAM = AWAY_TEAM AND OWN_GOAL = TRUE) AS calc_home_goals,
        COUNT_IF(TEAM = AWAY_TEAM AND OWN_GOAL = FALSE)
            + COUNT_IF(TEAM = HOME_TEAM AND OWN_GOAL = TRUE) AS calc_away_goals
    FROM FIFA_WORLD_CUP.PUBLIC.GOALSCORERS
    GROUP BY DATE, HOME_TEAM, AWAY_TEAM
)
SELECT
    COUNT(*) AS total_matches_with_goals,
    COUNT_IF(gc.calc_home_goals = r.HOME_SCORE AND gc.calc_away_goals = r.AWAY_SCORE) AS score_matches,
    COUNT_IF(gc.calc_home_goals != r.HOME_SCORE OR gc.calc_away_goals != r.AWAY_SCORE) AS score_mismatches
FROM goal_counts gc
JOIN FIFA_WORLD_CUP.PUBLIC.RESULTS r
    ON gc.DATE = r.DATE AND gc.HOME_TEAM = r.HOME_TEAM AND gc.AWAY_TEAM = r.AWAY_TEAM;

-- 6. Null scores: investigação (partidas futuras)
SELECT DATE, HOME_TEAM, AWAY_TEAM, HOME_SCORE, AWAY_SCORE, TOURNAMENT
FROM FIFA_WORLD_CUP.PUBLIC.RESULTS
WHERE HOME_SCORE IS NULL
ORDER BY DATE DESC
LIMIT 10;
