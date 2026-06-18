# Snowflake Data Quality Analysis

Análise de qualidade de dados utilizando **Snowflake** e **CoCo (Cortex Code)** como AI coding agent. O projeto cobre dois datasets distintos com checks automatizados de DQ e análises analíticas.

## Stack

![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?style=flat&logo=snowflake&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-4479A1?style=flat&logo=postgresql&logoColor=white)
![CoCo](https://img.shields.io/badge/CoCo-AI%20Agent-blueviolet)

## Estrutura

```
snowflake-data-quality/
├── tpch_analysis/
│   └── sql/
│       ├── 01_top_customers.sql         # Ranking de clientes por receita
│       ├── 02_monthly_revenue_trend.sql # Tendência MoM com window functions
│       └── 03_data_quality_checks.sql   # Checks de nulos, duplicatas e integridade
└── fifa_world_cup/
    ├── sql/
    │   ├── 01_setup.sql                 # Criação de banco, stage e tabelas
    │   └── 02_data_quality_checks.sql   # Checks completos de DQ
    └── reports/
        └── data_quality_report.md       # Relatório executivo de DQ
```

## Datasets

### 1. TPCH_SF1 (Snowflake Sample Data)
Dataset de benchmark TPC-H com 1,5M de pedidos. Usado para análises analíticas e validação de integridade de dados.

**Checks executados:**
| Check | Resultado |
|-------|-----------|
| Valores nulos | ✅ PASS — 0 nulos em todos os campos |
| Chaves duplicadas | ✅ PASS — 0 duplicatas em O_ORDERKEY |
| Preço vs line items | ⚠️ ARTIFACT — diferença máxima de $0.11 (rounding TPC-H) |
| Integridade referencial | ✅ PASS — 0 órfãos em LINEITEM e ORDERS |

### 2. FIFA World Cup (1872–2026)
Dataset histórico de partidas internacionais de futebol com 49.353 resultados e 47.601 gols registrados.

**Checks executados:**
| Check | Resultado |
|-------|-----------|
| Valores nulos — RESULTS | ⚠️ 72 nulos em scores (partidas futuras da Copa 2026) |
| Valores nulos — GOALSCORERS | ✅ PASS |
| Partidas duplicadas | ⚠️ 1 duplicata (Taiti vs Nova Caledônia, 1974) |
| Integridade referencial | ✅ PASS — 0 gols órfãos |
| Consistência de placar | ℹ️ Cobertura histórica de gols cresce de 0% (pré-1916) para 45% (2020s) |

**Veredicto:** Dataset aprovado para modelagem ML.

## Análises

- **Top 10 clientes por receita** com JOIN em 3 tabelas (CUSTOMER, ORDERS, NATION)
- **Tendência mensal de receita** com `LAG()` para cálculo de crescimento MoM
- **Floating-point rounding investigation** — distinguindo bug real de artifact de benchmark
- **Score consistency check** cruzando tabela de gols com placar registrado

## Como reproduzir

1. Criar conta em [signup.snowflake.com/cortex-code](https://signup.snowflake.com/cortex-code) (trial gratuito)
2. Abrir o CoCo Desktop e conectar a conta
3. Executar os SQLs na ordem numerada de cada pasta
4. Para o dataset FIFA, fazer upload dos CSVs antes de executar `01_setup.sql`

## Sobre

Projeto desenvolvido como parte do portfólio de **Data Quality & Analytics** com foco em validação de dados em ambientes cloud.

**Autor:** Laura Saporski | [GitHub](https://github.com/laaurasaporski) | [LinkedIn](https://linkedin.com/in/laurasaporski)
