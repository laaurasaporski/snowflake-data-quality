# Relatório de Qualidade de Dados — FIFA World Cup

**Dataset:** Partidas internacionais de futebol (1872–2026)  
**Tabelas:** `FIFA_WORLD_CUP.PUBLIC.RESULTS` | `FIFA_WORLD_CUP.PUBLIC.GOALSCORERS`  
**Ferramenta:** Snowflake + CoCo (Cortex Code AI Agent)  
**Data:** Junho 2026

---

## Sumário Executivo

O dataset FIFA World Cup apresenta **alta qualidade e está aprovado para modelagem ML**. As duas tabelas foram carregadas com sucesso no Snowflake com integridade referencial perfeita. Os únicos desvios encontrados são esperados e documentados: placar nulo em partidas futuras da Copa 2026 e cobertura histórica limitada de gols em registros anteriores a 1916.

---

## Volume de Dados

| Tabela | Registros |
|--------|-----------|
| RESULTS | 49.353 partidas (1872–2026) |
| GOALSCORERS | 47.601 gols registrados |
| Times distintos | 327 |
| Torneios distintos | 198 |
| Artilheiros distintos | 15.334 |

---

## Checks de Qualidade

### 1. Valores Nulos

| Tabela | Campo | Nulos | Status |
|--------|-------|-------|--------|
| RESULTS | HOME_SCORE / AWAY_SCORE | 72 | ⚠️ Esperado |
| RESULTS | Demais campos | 0 | ✅ PASS |
| GOALSCORERS | Todos os campos | 0 | ✅ PASS |

**Análise:** Os 72 nulos em placar correspondem exclusivamente a partidas futuras da Copa do Mundo 2026 ainda não disputadas. Não representam problema de qualidade.

### 2. Duplicatas

| Check | Resultado | Status |
|-------|-----------|--------|
| Partidas duplicadas (DATE + HOME_TEAM + AWAY_TEAM) | 1 caso | ⚠️ Isolado |

**Análise:** Um único registro duplicado identificado — Taiti vs Nova Caledônia (1974). Caso isolado sem impacto em análises agregadas.

### 3. Integridade Referencial

| Check | Resultado | Status |
|-------|-----------|--------|
| Gols sem partida correspondente | 0 | ✅ PASS |
| Partidas sem registro de gols | Esperado (jogos 0x0 + cobertura histórica) | ℹ️ INFO |

**Análise:** Integridade referencial perfeita. A ausência de gols em partidas históricas é explicada pela cobertura progressiva do dataset: 0% antes de 1916, chegando a ~45% na década de 2020.

### 4. Consistência de Placar

| Check | Resultado | Status |
|-------|-----------|--------|
| Gols calculados vs placar registrado | Divergência em partidas com cobertura parcial | ℹ️ INFO |

**Análise:** A inconsistência de placar ocorre em partidas históricas onde o registro de gols é incompleto — característica conhecida do dataset, não um defeito de dados.

---

## Recomendações

| # | Prioridade | Recomendação |
|---|-----------|--------------|
| 1 | Alta | Filtrar `WHERE HOME_SCORE IS NOT NULL` em análises de resultado |
| 2 | Média | Remover ou marcar o duplicado de 1974 antes de modelagem |
| 3 | Baixa | Limitar análises de artilharia ao período pós-1950 para maior confiabilidade |
| 4 | Info | Implementar Snowflake DMFs para monitoramento contínuo em atualizações futuras |

---

## Conclusão

**Veredicto: APROVADO para modelagem ML.**

O dataset apresenta excelente qualidade para o período moderno (pós-1950). Os desvios identificados são rastreáveis, documentados e não comprometem a confiabilidade das análises. O modelo de predição de Copa do Mundo pode ser treinado com segurança utilizando este dataset como base.

---

*Análise realizada com Snowflake + CoCo Desktop | github.com/laaurasaporski/snowflake-data-quality*
