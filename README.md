# Credit Portfolio Risk Analytics

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced-blue)
![PLpgSQL](https://img.shields.io/badge/PL%2FpgSQL-Stored%20Functions-success)
![Risco de Crédito](https://img.shields.io/badge/Domain-Risco%20de%20Cr%C3%A9dito-darkred)
![Data Analytics](https://img.shields.io/badge/Data-Analytics-orange)
![Power BI](https://img.shields.io/badge/Power%20BI-Em%20Desenvolvimento-F2C811?logo=powerbi&logoColor=black)
![License](https://img.shields.io/badge/License-MIT-green)

Projeto de **Análise de Risco de Crédito** desenvolvido em **PostgreSQL**, simulando o ambiente analítico de uma instituição financeira para monitoramento de carteira, concentração de risco, inadimplência, Stress Test e cálculo de **Expected Credit Loss (PD × LGD × EAD)**.

---

# Visão Geral

Este projeto foi desenvolvido para simular um **ecossistema de monitoramento de risco de crédito** semelhante ao utilizado por bancos, fintechs, FIDCs e instituições financeiras.

A solução automatiza todo o processo de consolidação e análise de uma carteira com **50.000 operações de crédito**, eliminando limitações comuns de controles em planilhas Excel e permitindo consultas, indicadores e análises em poucos segundos através do PostgreSQL.

Além da construção do banco de dados, foram implementadas rotinas para geração automática de indicadores executivos, monitoramento diário da carteira, análises de concentração, simulações de cenários de estresse e cálculo da perda esperada (Expected Credit Loss).

---

# Arquitetura da Solução

```mermaid
flowchart TD

A[CSV<br>50.000 Operações]

B[credito_operacoes]

C[Monitoramento Diário]

D[Concentração]

E[Stress Test]

F[Expected Credit Loss]

G[Auditoria]

H[Painel Executivo]

I[Power BI Dashboard]

A --> B

B --> C

B --> D

B --> E

B --> F

B --> G

C --> H

D --> H

E --> H

F --> H

G --> H

H --> I
```

---

# Principais Funcionalidades

- Monitoramento diário da carteira
- Indicadores executivos automatizados
- Análise de inadimplência
- Exposure at Default (EAD)
- Concentração de clientes
- Top 10 Exposição
- Índice HHI
- Aging da carteira
- Distribuição por Rating
- Stress Test
- Expected Credit Loss (PD × LGD × EAD)
- Auditoria de alterações
- Otimização de consultas SQL

---

# Resumo da Carteira

| Indicador | Valor |
|---------|------:|
| Operações de Crédito | 50.000 |
| Clientes | 14.438 |
| Saldo da Carteira | R$ 9,91 bilhões |
| Taxa de Inadimplência | 5,97% |
| Clientes Estratégicos | 16,71% |
| HHI | 0,000959 |

---

# Tecnologias

- PostgreSQL
- SQL
- PL/pgSQL
- Git
- GitHub
- Power BI *(Dashboard em desenvolvimento)*

---

# Técnicas SQL Aplicadas

- Common Table Expressions (CTE)
- Window Functions
- CASE
- Aggregate Functions
- Ranking Functions
- Views
- Stored Functions
- Procedures
- Índices
- EXPLAIN ANALYZE
- Otimização de Performance

---

# Dashboard

> Dashboard em Power BI em processo.

Será disponibilizado um painel executivo contendo:

- Visão Geral da Carteira
- Evolução da Inadimplência
- Concentração de Clientes
- Exposição por Rating
- Stress Test
- Expected Credit Loss
- Indicadores Executivos

---

# Conceitos de Negócio Implementados

- Monitoramento de Carteira
- Risco de Crédito
- Exposure at Default (EAD)
- Probability of Default (PD)
- Loss Given Default (LGD)
- Expected Credit Loss (ECL)
- Concentração de Carteira
- Rating de Crédito
- Stress Testing
- Analytics aplicado ao Crédito

---

# Próximas Evoluções

- IFRS 9
- Stage Allocation
- Migration Matrix
- Vintage Analysis
- Roll Rate
- Modelagem Estatística de PD
- Machine Learning aplicado ao Crédito

---

# Autor

Projeto desenvolvido para demonstrar competências em **SQL**, **Análise de Dados** e **Risco de Crédito**, simulando processos utilizados por instituições financeiras para monitoramento e gestão de carteiras de crédito.
