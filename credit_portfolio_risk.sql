/*CREATE SCHEMA risco_credito;*/

/*SELECT schema_name
FROM information_schema.schemata;*/

/*CREATE TABLE risco_credito.clientes
(
    id_cliente VARCHAR(20) PRIMARY KEY,

    grupo_economico VARCHAR(20),

    segmento VARCHAR(10) NOT NULL,

    estado CHAR(2) NOT NULL,

    rating VARCHAR(5) NOT NULL,

    cliente_estrategico BOOLEAN DEFAULT FALSE,


    CONSTRAINT chk_segmento
    CHECK (
        segmento IN ('PF','PJ','AGRO')
    ),


    CONSTRAINT chk_estado
    CHECK (
        length(estado)=2
    ),


    CONSTRAINT chk_rating
    CHECK (
        rating IN 
        (
            'AAA',
            'AA',
            'A',
            'BBB',
            'BB',
            'B',
            'CCC'
        )
    )
);*/


/*SELECT *
FROM risco_credito.clientes;*/

/*CREATE TABLE risco_credito.credito_operacoes
(
    id_operacao VARCHAR(20) PRIMARY KEY,

    id_cliente VARCHAR(20) NOT NULL,


    grupo_economico VARCHAR(20),

    segmento VARCHAR(10) NOT NULL,

    produto VARCHAR(50) NOT NULL,

    estado CHAR(2) NOT NULL,

    rating VARCHAR(5) NOT NULL,


    valor_original NUMERIC(15,2) NOT NULL,

    saldo_devedor NUMERIC(15,2) NOT NULL,

    limite_credito NUMERIC(15,2),


    taxa_juros NUMERIC(8,4),


    data_concessao DATE NOT NULL,

    data_vencimento DATE NOT NULL,


    dias_atraso INTEGER DEFAULT 0,


    status VARCHAR(20) NOT NULL,


    cliente_estrategico BOOLEAN DEFAULT FALSE,


    CONSTRAINT fk_cliente

    FOREIGN KEY(id_cliente)

    REFERENCES risco_credito.clientes(id_cliente),



    CONSTRAINT chk_segmento_operacao

    CHECK (

        segmento IN ('PF','PJ','AGRO')

    ),



    CONSTRAINT chk_rating_operacao

    CHECK (

        rating IN

        (

            'AAA',
            'AA',
            'A',
            'BBB',
            'BB',
            'B',
            'CCC'

        )

    ),



    CONSTRAINT chk_valores_credito

    CHECK (

        valor_original >= 0

        AND saldo_devedor >= 0

    ),



    CONSTRAINT chk_atraso

    CHECK (

        dias_atraso >= 0

    ),



    CONSTRAINT chk_status

    CHECK (

        status IN

        (

            'Ativa',
            'Inadimplente',
            'Liquidada'

        )

    )

);*/

/*SELECT *
FROM risco_credito.credito_operacoes;*/



/*-- =====================================================
-- CRIAÇÃO DE ÍNDICES
-- CREDIT PORTFOLIO RISK ANALYTICS
-- =====================================================


-- Índice para consultas por cliente
CREATE INDEX idx_credito_operacoes_cliente

ON risco_credito.credito_operacoes(id_cliente);



-- Índice para análises de rating
CREATE INDEX idx_credito_operacoes_rating

ON risco_credito.credito_operacoes(rating);



-- Índice para inadimplência e status da operação
CREATE INDEX idx_credito_operacoes_status

ON risco_credito.credito_operacoes(status);



-- Índice para aging da carteira
CREATE INDEX idx_credito_operacoes_atraso

ON risco_credito.credito_operacoes(dias_atraso);



-- Índice para análises por segmento
CREATE INDEX idx_credito_operacoes_segmento

ON risco_credito.credito_operacoes(segmento);



-- Índice temporal da carteira
CREATE INDEX idx_credito_operacoes_data_concessao

ON risco_credito.credito_operacoes(data_concessao);*/

/*SELECT
    schemaname,
    tablename,
    indexname
FROM pg_indexes
WHERE schemaname = 'risco_credito';*/

/*SELECT COUNT(*) AS quantidade_clientes
FROM risco_credito.clientes;*/

/*SELECT *
FROM risco_credito.clientes
LIMIT 10;*/

/*SELECT COUNT(*) AS quantidade_operacoes
FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.credito_operacoes
LIMIT 5;*/

/*SELECT COUNT(*) AS clientes_sem_cadastro
FROM risco_credito.credito_operacoes o
LEFT JOIN risco_credito.clientes c
ON o.id_cliente = c.id_cliente
WHERE c.id_cliente IS NULL;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_carteira_resumo AS

SELECT

    COUNT(id_operacao) AS quantidade_operacoes,

    COUNT(DISTINCT id_cliente) AS quantidade_clientes,

    SUM(valor_original) AS valor_total_concedido,

    SUM(saldo_devedor) AS saldo_total_carteira,

    AVG(valor_original) AS ticket_medio_operacao,

    AVG(saldo_devedor) AS saldo_medio_operacao

FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.vw_carteira_resumo;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_inadimplencia AS

SELECT

    COUNT(*) AS quantidade_operacoes,

    COUNT(DISTINCT id_cliente) AS clientes_inadimplentes,

    SUM(saldo_devedor) AS saldo_inadimplente,

    ROUND(
        SUM(saldo_devedor) /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS percentual_inadimplencia


FROM risco_credito.credito_operacoes

WHERE status = 'Inadimplente';*/

/*SELECT *
FROM risco_credito.vw_inadimplencia;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_exposicao_rating AS

SELECT

    rating,

    COUNT(id_operacao) AS quantidade_operacoes,

    COUNT(DISTINCT id_cliente) AS quantidade_clientes,

    SUM(saldo_devedor) AS saldo_exposto,

    ROUND(
        SUM(saldo_devedor) /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS percentual_carteira


FROM risco_credito.credito_operacoes

GROUP BY rating

ORDER BY
    CASE rating
        WHEN 'AAA' THEN 1
        WHEN 'AA' THEN 2
        WHEN 'A' THEN 3
        WHEN 'BBB' THEN 4
        WHEN 'BB' THEN 5
        WHEN 'B' THEN 6
        WHEN 'CCC' THEN 7
    END;*/

/*SELECT *
FROM risco_credito.vw_exposicao_rating;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_aging_carteira AS

WITH aging AS (

    SELECT

        id_operacao,

        saldo_devedor,

        CASE

            WHEN dias_atraso = 0 THEN '0 dias'

            WHEN dias_atraso BETWEEN 1 AND 30 THEN '1-30'

            WHEN dias_atraso BETWEEN 31 AND 60 THEN '31-60'

            WHEN dias_atraso BETWEEN 61 AND 90 THEN '61-90'

            WHEN dias_atraso BETWEEN 91 AND 180 THEN '91-180'

            WHEN dias_atraso > 180 THEN '180+'

        END AS aging_bucket


    FROM risco_credito.credito_operacoes

)


SELECT


    aging_bucket,


    COUNT(id_operacao) AS quantidade_operacoes,


    SUM(saldo_devedor) AS saldo_exposto,


    ROUND(

        SUM(saldo_devedor) /

        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        )

        * 100

    ,2) AS percentual_carteira


FROM aging


GROUP BY aging_bucket


ORDER BY

    CASE

        WHEN aging_bucket = '0 dias' THEN 1

        WHEN aging_bucket = '1-30' THEN 2

        WHEN aging_bucket = '31-60' THEN 3

        WHEN aging_bucket = '61-90' THEN 4

        WHEN aging_bucket = '91-180' THEN 5

        WHEN aging_bucket = '180+' THEN 6

    END;*/

/*SELECT *
FROM risco_credito.vw_aging_carteira;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_top_clientes AS

SELECT

    id_cliente,

    grupo_economico,

    COUNT(*) AS quantidade_operacoes,

    SUM(saldo_devedor) AS saldo_exposto,

    ROUND(
        SUM(saldo_devedor) /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS percentual_carteira

FROM risco_credito.credito_operacoes

GROUP BY
    id_cliente,
    grupo_economico

ORDER BY saldo_exposto DESC;*/

/*SELECT *
FROM risco_credito.vw_top_clientes
LIMIT 20;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_top_grupos AS

SELECT

    grupo_economico,

    COUNT(DISTINCT id_cliente) AS quantidade_clientes,

    COUNT(*) AS quantidade_operacoes,

    SUM(saldo_devedor) AS saldo_exposto,

    ROUND(
        SUM(saldo_devedor) /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS percentual_carteira

FROM risco_credito.credito_operacoes

GROUP BY grupo_economico

ORDER BY saldo_exposto DESC;*/

/*SELECT *
FROM risco_credito.vw_top_grupos
LIMIT 20;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_hhi_carteira AS

WITH participacao AS (

    SELECT
        id_cliente,
        SUM(saldo_devedor) AS saldo_cliente,

        SUM(saldo_devedor) /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) AS participacao

    FROM risco_credito.credito_operacoes

    GROUP BY id_cliente

)

SELECT

    COUNT(*) AS quantidade_clientes,

    ROUND(SUM(participacao * participacao)::numeric,6) AS hhi,

    CASE

        WHEN SUM(participacao * participacao) < 0.10
            THEN 'Baixa concentração'

        WHEN SUM(participacao * participacao) < 0.18
            THEN 'Concentração moderada'

        ELSE 'Alta concentração'

    END AS classificacao

FROM participacao;*/

/*SELECT *
FROM risco_credito.vw_hhi_carteira;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_ranking_clientes AS

SELECT

    id_cliente,

    grupo_economico,

    SUM(saldo_devedor) AS saldo_exposto,

    RANK() OVER (
        ORDER BY SUM(saldo_devedor) DESC
    ) AS ranking,

    DENSE_RANK() OVER (
        ORDER BY SUM(saldo_devedor) DESC
    ) AS dense_ranking,

    ROUND(
        SUM(saldo_devedor)
        /
        SUM(SUM(saldo_devedor)) OVER ()
        *100
    ,2) AS percentual_carteira

FROM risco_credito.credito_operacoes

GROUP BY

    id_cliente,
    grupo_economico;*/

/*SELECT *
FROM risco_credito.vw_ranking_clientes
ORDER BY ranking
LIMIT 20;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_decis_exposicao AS

WITH exposicao_clientes AS (

    SELECT

        id_cliente,

        grupo_economico,

        SUM(saldo_devedor) AS saldo_exposto

    FROM risco_credito.credito_operacoes

    GROUP BY
        id_cliente,
        grupo_economico

)

SELECT

    id_cliente,

    grupo_economico,

    saldo_exposto,

    NTILE(10) OVER (
        ORDER BY saldo_exposto DESC
    ) AS decil_exposicao

FROM exposicao_clientes;*/

/*SELECT

    decil_exposicao,

    COUNT(*) AS quantidade_clientes,

    ROUND(SUM(saldo_exposto),2) AS saldo_total,

    ROUND(AVG(saldo_exposto),2) AS saldo_medio,

    ROUND(
        SUM(saldo_exposto)
        /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS percentual_carteira

FROM risco_credito.vw_decis_exposicao

GROUP BY decil_exposicao

ORDER BY decil_exposicao;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_evolucao_mensal AS

SELECT

    DATE_TRUNC('month', data_concessao) AS mes,

    COUNT(*) AS quantidade_operacoes,

    SUM(valor_original) AS valor_concedido,

    SUM(saldo_devedor) AS saldo_atual

FROM risco_credito.credito_operacoes

GROUP BY DATE_TRUNC('month', data_concessao)

ORDER BY mes;*/

/*SELECT *
FROM risco_credito.vw_evolucao_mensal;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_evolucao_mensal_lag AS

SELECT

    mes,

    quantidade_operacoes,

    valor_concedido,

    saldo_atual,

    LAG(valor_concedido) OVER (
        ORDER BY mes
    ) AS valor_mes_anterior,

    ROUND(
        (
            valor_concedido -
            LAG(valor_concedido) OVER (ORDER BY mes)
        )
        /
        NULLIF(
            LAG(valor_concedido) OVER (ORDER BY mes),
            0
        ) * 100
    ,2) AS variacao_percentual

FROM risco_credito.vw_evolucao_mensal

ORDER BY mes;*/

/*SELECT *
FROM risco_credito.vw_evolucao_mensal_lag;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_dashboard_executivo AS

SELECT

    COUNT(*) AS total_operacoes,

    COUNT(DISTINCT id_cliente) AS total_clientes,

    ROUND(SUM(valor_original),2) AS valor_concedido,

    ROUND(SUM(saldo_devedor),2) AS saldo_carteira,

    ROUND(AVG(valor_original),2) AS ticket_medio,

    ROUND(
        SUM(saldo_devedor)
        FILTER (WHERE status = 'Inadimplente'),
        2
    ) AS saldo_inadimplente,

    ROUND(
        SUM(saldo_devedor)
        FILTER (WHERE status = 'Inadimplente')
        /
        NULLIF(SUM(saldo_devedor),0)
        *100,
        2
    ) AS percentual_inadimplencia,

    ROUND(
        AVG(taxa_juros)*100,
        2
    ) AS taxa_media,

    ROUND(
        AVG(dias_atraso),
        2
    ) AS atraso_medio,

    ROUND(
        SUM(saldo_devedor)
        FILTER (WHERE cliente_estrategico = TRUE),
        2
    ) AS saldo_clientes_estrategicos,

    ROUND(
        SUM(saldo_devedor)
        FILTER (WHERE cliente_estrategico = TRUE)
        /
        NULLIF(SUM(saldo_devedor),0)
        *100,
        2
    ) AS percentual_clientes_estrategicos

FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.vw_dashboard_executivo;*/

/*CREATE INDEX idx_operacao_cliente
ON risco_credito.credito_operacoes(id_cliente);

CREATE INDEX idx_operacao_grupo
ON risco_credito.credito_operacoes(grupo_economico);

CREATE INDEX idx_operacao_rating
ON risco_credito.credito_operacoes(rating);

CREATE INDEX idx_operacao_segmento
ON risco_credito.credito_operacoes(segmento);

CREATE INDEX idx_operacao_status
ON risco_credito.credito_operacoes(status);

CREATE INDEX idx_operacao_data
ON risco_credito.credito_operacoes(data_concessao);

CREATE INDEX idx_operacao_atraso
ON risco_credito.credito_operacoes(dias_atraso);*/

/*EXPLAIN ANALYZE

SELECT

    rating,

    SUM(saldo_devedor)

FROM risco_credito.credito_operacoes

WHERE rating='AAA'

GROUP BY rating;*/

/*CREATE MATERIALIZED VIEW risco_credito.mv_dashboard_executivo AS

SELECT

    COUNT(*) AS total_operacoes,

    COUNT(DISTINCT id_cliente) AS total_clientes,

    SUM(valor_original) AS valor_original,

    SUM(saldo_devedor) AS saldo_carteira,

    AVG(valor_original) AS ticket_medio,

    SUM(
        CASE
            WHEN status='Inadimplente'
            THEN saldo_devedor
            ELSE 0
        END
    ) AS saldo_inadimplente,

    SUM(
        CASE
            WHEN status='Inadimplente'
            THEN saldo_devedor
            ELSE 0
        END
    ) / SUM(saldo_devedor) *100
        AS percentual_inadimplencia

FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.mv_dashboard_executivo;*/

/*CREATE TABLE risco_credito.auditoria_credito (

    id_auditoria BIGSERIAL PRIMARY KEY,

    data_alteracao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    usuario_bd TEXT DEFAULT CURRENT_USER,

    tipo_operacao VARCHAR(20),

    id_operacao VARCHAR(20),

    saldo_antigo NUMERIC(18,2),

    saldo_novo NUMERIC(18,2),

    rating_antigo VARCHAR(5),

    rating_novo VARCHAR(5),

    status_antigo VARCHAR(30),

    status_novo VARCHAR(30)

);*/

/*CREATE OR REPLACE FUNCTION risco_credito.fn_auditoria_credito()

RETURNS TRIGGER

LANGUAGE plpgsql

AS
$$

BEGIN

INSERT INTO risco_credito.auditoria_credito
(

tipo_operacao,

id_operacao,

saldo_antigo,

saldo_novo,

rating_antigo,

rating_novo,

status_antigo,

status_novo

)

VALUES
(

TG_OP,

OLD.id_operacao,

OLD.saldo_devedor,

NEW.saldo_devedor,

OLD.rating,

NEW.rating,

OLD.status,

NEW.status

);

RETURN NEW;

END;

$$;*/

/*CREATE TRIGGER trg_auditoria_credito

AFTER UPDATE

ON risco_credito.credito_operacoes

FOR EACH ROW

EXECUTE FUNCTION risco_credito.fn_auditoria_credito();*/

/*SELECT *

FROM risco_credito.credito_operacoes

LIMIT 1;*/

/*UPDATE risco_credito.credito_operacoes

SET

saldo_devedor = saldo_devedor + 10000,

rating = 'BB',

status = 'Ativa'

WHERE id_operacao='OP-0000001';*/

/*SELECT *

FROM risco_credito.auditoria_credito;*/

/*SELECT

    COUNT(*) AS total_operacoes,

    COUNT(DISTINCT id_cliente) AS total_clientes,

    ROUND(SUM(saldo_devedor),2) AS saldo_carteira,

    ROUND(AVG(saldo_devedor),2) AS ticket_medio,

    ROUND(

        SUM(

            CASE
                WHEN status='Inadimplente'
                THEN saldo_devedor
                ELSE 0
            END

        ),2

    ) AS saldo_inadimplente,

    ROUND(

        SUM(

            CASE
                WHEN status='Inadimplente'
                THEN saldo_devedor
                ELSE 0
            END

        )

        /

        SUM(saldo_devedor)

        *100

    ,2) AS inadimplencia_percentual

FROM risco_credito.credito_operacoes;*/

/*SELECT

    estado,

    COUNT(*) AS operacoes,

    ROUND(SUM(saldo_devedor),2) AS saldo,

    ROUND(

        SUM(saldo_devedor)

        /

        (

            SELECT SUM(saldo_devedor)

            FROM risco_credito.credito_operacoes

        )*100

    ,2) AS percentual

FROM risco_credito.credito_operacoes

GROUP BY estado

ORDER BY saldo DESC;*/

/*SELECT

    produto,

    COUNT(*) AS operacoes,

    ROUND(SUM(saldo_devedor),2) AS saldo,

    ROUND(

        SUM(saldo_devedor)

        /

        (

            SELECT SUM(saldo_devedor)

            FROM risco_credito.credito_operacoes

        )*100

    ,2) percentual

FROM risco_credito.credito_operacoes

GROUP BY produto

ORDER BY saldo DESC;*/

/*SELECT

    produto,

    COUNT(*) AS operacoes,

    ROUND(SUM(saldo_devedor),2) AS saldo,

    ROUND(

        SUM(

            CASE

                WHEN status='Inadimplente'

                THEN saldo_devedor

                ELSE 0

            END

        )

    ,2) AS saldo_inadimplente,

    ROUND(

        SUM(

            CASE

                WHEN status='Inadimplente'

                THEN saldo_devedor

                ELSE 0

            END

        )

        /

        SUM(saldo_devedor)

        *100

    ,2) AS inadimplencia_percentual

FROM risco_credito.credito_operacoes

GROUP BY produto

ORDER BY inadimplencia_percentual DESC;*/

/*SELECT

    rating,

    CASE

        WHEN dias_atraso = 0 THEN '0 dias'
        WHEN dias_atraso BETWEEN 1 AND 30 THEN '1-30'
        WHEN dias_atraso BETWEEN 31 AND 60 THEN '31-60'
        WHEN dias_atraso BETWEEN 61 AND 90 THEN '61-90'
        WHEN dias_atraso BETWEEN 91 AND 180 THEN '91-180'
        ELSE '180+'

    END AS aging,

    COUNT(*) AS operacoes,

    ROUND(SUM(saldo_devedor),2) AS saldo

FROM risco_credito.credito_operacoes

GROUP BY

rating,

CASE

    WHEN dias_atraso = 0 THEN '0 dias'
    WHEN dias_atraso BETWEEN 1 AND 30 THEN '1-30'
    WHEN dias_atraso BETWEEN 31 AND 60 THEN '31-60'
    WHEN dias_atraso BETWEEN 61 AND 90 THEN '61-90'
    WHEN dias_atraso BETWEEN 91 AND 180 THEN '91-180'
    ELSE '180+'

END

ORDER BY rating, aging;*/

/*SELECT *
FROM risco_credito.vw_top_clientes
LIMIT 1;*/

/*WITH top10 AS
(
    SELECT
        id_cliente,
        SUM(saldo_devedor) AS saldo_cliente
    FROM risco_credito.credito_operacoes
    GROUP BY id_cliente
    ORDER BY saldo_cliente DESC
    LIMIT 10
)

SELECT
    ROUND(
        SUM(saldo_cliente)
        /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS cobertura_top10
FROM top10;*/

/*SELECT
    CASE
        WHEN limite_credito < 50000 THEN 'Até 50 mil'
        WHEN limite_credito >= 50000
             AND limite_credito < 200000 THEN '50 mil - 200 mil'
        WHEN limite_credito >= 200000
             AND limite_credito < 1000000 THEN '200 mil - 1 milhão'
        ELSE 'Acima de 1 milhão'
    END AS faixa_limite,

    COUNT(*) AS quantidade_operacoes,

    COUNT(DISTINCT id_cliente) AS quantidade_clientes,

    ROUND(SUM(saldo_devedor),2) AS saldo_exposto,

    ROUND(AVG(saldo_devedor),2) AS ticket_medio,

    ROUND(
        SUM(saldo_devedor)
        /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS percentual_carteira

FROM risco_credito.credito_operacoes

GROUP BY
    CASE
        WHEN limite_credito < 50000 THEN 'Até 50 mil'
        WHEN limite_credito >= 50000
             AND limite_credito < 200000 THEN '50 mil - 200 mil'
        WHEN limite_credito >= 200000
             AND limite_credito < 1000000 THEN '200 mil - 1 milhão'
        ELSE 'Acima de 1 milhão'
    END

ORDER BY
    MIN(limite_credito);*/

/*SELECT
    rating,

    COUNT(*) AS quantidade_operacoes,

    ROUND(AVG(taxa_juros) * 100, 2) AS taxa_media_percentual,

    ROUND(AVG(dias_atraso), 2) AS atraso_medio,

    ROUND(AVG(saldo_devedor), 2) AS saldo_medio

FROM risco_credito.credito_operacoes

GROUP BY rating

ORDER BY
    CASE rating
        WHEN 'AAA' THEN 1
        WHEN 'AA'  THEN 2
        WHEN 'A'   THEN 3
        WHEN 'BBB' THEN 4
        WHEN 'BB'  THEN 5
        WHEN 'B'   THEN 6
        WHEN 'CCC' THEN 7
    END;*/

/*SELECT

    cliente_estrategico,

    COUNT(*) AS quantidade_operacoes,

    COUNT(DISTINCT id_cliente) AS quantidade_clientes,

    ROUND(SUM(saldo_devedor),2) AS saldo_exposto,

    ROUND(AVG(saldo_devedor),2) AS ticket_medio,

    ROUND(
        SUM(saldo_devedor)
        /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS percentual_carteira

FROM risco_credito.credito_operacoes

GROUP BY cliente_estrategico

ORDER BY cliente_estrategico DESC;*/

/*SELECT

    status,

    COUNT(*) AS quantidade_operacoes,

    COUNT(DISTINCT id_cliente) AS quantidade_clientes,

    ROUND(SUM(saldo_devedor),2) AS saldo_exposto,

    ROUND(AVG(saldo_devedor),2) AS ticket_medio,

    ROUND(AVG(dias_atraso),2) AS atraso_medio,

    ROUND(AVG(taxa_juros) * 100,2) AS taxa_media_percentual,

    ROUND(
        SUM(saldo_devedor)
        /
        (
            SELECT SUM(saldo_devedor)
            FROM risco_credito.credito_operacoes
        ) * 100
    ,2) AS percentual_carteira

FROM risco_credito.credito_operacoes

GROUP BY status

ORDER BY saldo_exposto DESC;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_early_warning_indicators AS

SELECT

    id_operacao,
    id_cliente,
    grupo_economico,
    segmento,
    produto,
    estado,
    rating,

    saldo_devedor,
    limite_credito,
    dias_atraso,


    -- Utilização do limite

    ROUND(
        (saldo_devedor / NULLIF(limite_credito,0)) * 100
    ,2) AS utilizacao_limite_percentual,


    -- Indicador de risco por rating

    CASE

        WHEN rating IN ('CCC','B') 
            THEN 'Alto Risco'

        WHEN rating IN ('BB')
            THEN 'Médio-Alto'

        WHEN rating IN ('BBB')
            THEN 'Médio'

        ELSE 'Baixo'

    END AS risco_rating,


    -- Indicador de atraso

    CASE

        WHEN dias_atraso = 0
            THEN 'Normal'

        WHEN dias_atraso BETWEEN 1 AND 30
            THEN 'Atenção'

        WHEN dias_atraso BETWEEN 31 AND 90
            THEN 'Alerta'

        WHEN dias_atraso > 90
            THEN 'Crítico'

    END AS indicador_atraso,


    -- Score simples de alerta

    CASE

        WHEN rating IN ('CCC','B')
             AND dias_atraso > 30
            THEN 'CRÍTICO'


        WHEN rating IN ('BB','B','CCC')
             OR dias_atraso > 30
             OR (saldo_devedor / NULLIF(limite_credito,0)) > 0.90
            THEN 'ATENÇÃO'


        ELSE 'NORMAL'

    END AS nivel_alerta


FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.vw_early_warning_indicators
LIMIT 20;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_watchlist_credito AS

WITH base AS (

SELECT

    id_cliente,
    grupo_economico,

    MAX(segmento) AS segmento,

    SUM(saldo_devedor) AS exposicao_total,

    MAX(rating) AS pior_rating,

    MAX(dias_atraso) AS maior_atraso,

    ROUND(
        AVG(
            saldo_devedor / NULLIF(limite_credito,0)
        ) * 100
    ,2) AS utilizacao_media_limite


FROM risco_credito.credito_operacoes


GROUP BY

    id_cliente,
    grupo_economico

)


SELECT


    id_cliente,

    grupo_economico,

    segmento,

    exposicao_total,

    pior_rating,

    maior_atraso,

    utilizacao_media_limite,


    CASE

        WHEN pior_rating IN ('CCC','B')
             AND maior_atraso > 90
            THEN 100


        WHEN pior_rating IN ('CCC','B')
            THEN 80


        WHEN pior_rating IN ('BB')
             OR maior_atraso > 60
            THEN 60


        WHEN maior_atraso > 30
            THEN 40


        ELSE 20

    END AS score_risco,


    RANK() OVER(

        ORDER BY

        CASE

            WHEN pior_rating IN ('CCC','B')
                 AND maior_atraso > 90
                THEN 100

            WHEN pior_rating IN ('CCC','B')
                THEN 80

            WHEN pior_rating IN ('BB')
                 OR maior_atraso > 60
                THEN 60

            WHEN maior_atraso > 30
                THEN 40

            ELSE 20

        END DESC,


        exposicao_total DESC

    ) AS ranking_risco



FROM base;*/

/*SELECT *

FROM risco_credito.vw_watchlist_credito

ORDER BY ranking_risco

LIMIT 20;*/

/*CREATE TABLE risco_credito.rating_historico (

    id_historico SERIAL PRIMARY KEY,

    id_cliente VARCHAR(20),

    data_referencia DATE,

    rating VARCHAR(5)

);*/

/*INSERT INTO risco_credito.rating_historico
(
    id_cliente,
    data_referencia,
    rating
)


SELECT

    id_cliente,

    data_concessao,

    rating


FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.rating_historico
LIMIT 20;*/

/*SELECT

    rating,

    COUNT(*) AS quantidade_clientes

FROM risco_credito.rating_historico

GROUP BY rating

ORDER BY

CASE

    WHEN rating='AAA' THEN 1
    WHEN rating='AA' THEN 2
    WHEN rating='A' THEN 3
    WHEN rating='BBB' THEN 4
    WHEN rating='BB' THEN 5
    WHEN rating='B' THEN 6
    WHEN rating='CCC' THEN 7

END;*/

/*CREATE TABLE risco_credito.rating_migracao (

    id_migracao SERIAL PRIMARY KEY,

    id_cliente VARCHAR(20),

    rating_inicial VARCHAR(5),

    rating_atual VARCHAR(5),

    data_referencia DATE

);*/

/*INSERT INTO risco_credito.rating_migracao
(
    id_cliente,
    rating_inicial,
    rating_atual,
    data_referencia
)


SELECT

    id_cliente,

    rating AS rating_inicial,


    CASE

        -- clientes críticos tendem a deteriorar

        WHEN dias_atraso > 90
             AND rating IN ('AAA','AA')
            THEN 'BBB'


        WHEN dias_atraso > 90
             AND rating IN ('A','BBB')
            THEN 'BB'


        WHEN dias_atraso > 180
            THEN 'CCC'


        -- clientes normais permanecem

        ELSE rating


    END AS rating_atual,


    CURRENT_DATE


FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.rating_migracao
LIMIT 20;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_matriz_migracao_rating AS


SELECT


    rating_inicial,


    rating_atual,


    COUNT(*) AS quantidade_clientes,


    ROUND(

        COUNT(*) * 100.0 /

        SUM(COUNT(*)) OVER(PARTITION BY rating_inicial)

    ,2) AS percentual_migracao



FROM risco_credito.rating_migracao


GROUP BY

    rating_inicial,

    rating_atual


ORDER BY


CASE rating_inicial

    WHEN 'AAA' THEN 1
    WHEN 'AA' THEN 2
    WHEN 'A' THEN 3
    WHEN 'BBB' THEN 4
    WHEN 'BB' THEN 5
    WHEN 'B' THEN 6
    WHEN 'CCC' THEN 7

END,


CASE rating_atual

    WHEN 'AAA' THEN 1
    WHEN 'AA' THEN 2
    WHEN 'A' THEN 3
    WHEN 'BBB' THEN 4
    WHEN 'BB' THEN 5
    WHEN 'B' THEN 6
    WHEN 'CCC' THEN 7

END;*/

/*SELECT *

FROM risco_credito.vw_matriz_migracao_rating;*/

/*CREATE TABLE risco_credito.monitoramento_carteira_diario (

    id_monitoramento SERIAL PRIMARY KEY,

    data_referencia DATE NOT NULL,

    quantidade_operacoes INTEGER,

    quantidade_clientes INTEGER,

    saldo_carteira NUMERIC(18,2),

    ticket_medio NUMERIC(18,2),

    saldo_inadimplente NUMERIC(18,2),

    percentual_inadimplencia NUMERIC(10,2),

    clientes_inadimplentes INTEGER,

    maior_exposicao_cliente NUMERIC(18,2),

    concentracao_top10 NUMERIC(10,2),

    hhi NUMERIC(10,6),

    exposicao_clientes_estrategicos NUMERIC(18,2),

    percentual_clientes_estrategicos NUMERIC(10,2),

    data_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);*/

/*CREATE OR REPLACE FUNCTION risco_credito.atualizar_monitoramento_carteira()

RETURNS VOID

LANGUAGE plpgsql

AS $$

DECLARE

    v_data_referencia DATE := CURRENT_DATE;

BEGIN


INSERT INTO risco_credito.monitoramento_carteira_diario
(

    data_referencia,

    quantidade_operacoes,

    quantidade_clientes,

    saldo_carteira,

    ticket_medio,

    saldo_inadimplente,

    percentual_inadimplencia,

    clientes_inadimplentes,

    maior_exposicao_cliente,

    concentracao_top10,

    hhi,

    exposicao_clientes_estrategicos,

    percentual_clientes_estrategicos

)


SELECT


    v_data_referencia,


    COUNT(DISTINCT id_operacao),


    COUNT(DISTINCT id_cliente),


    SUM(saldo_devedor),


    AVG(saldo_devedor),


    SUM(
        CASE
            WHEN dias_atraso > 90
            THEN saldo_devedor
            ELSE 0
        END
    ),


    ROUND(

        SUM(
            CASE
                WHEN dias_atraso > 90
                THEN saldo_devedor
                ELSE 0
            END
        )

        /

        SUM(saldo_devedor)

        *

        100

    ,2),



    COUNT(
        DISTINCT
        CASE
            WHEN dias_atraso > 90
            THEN id_cliente
        END
    ),



    (

        SELECT MAX(exposicao_cliente)

        FROM

        (

            SELECT

            id_cliente,

            SUM(saldo_devedor) AS exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) x

    ),



    (

        SELECT

        ROUND(

            SUM(saldo_devedor)

            /

            (

                SELECT SUM(saldo_devedor)

                FROM risco_credito.credito_operacoes

            )

            *

            100

        ,2)

        FROM

        (

            SELECT saldo_devedor

            FROM risco_credito.credito_operacoes

            GROUP BY id_operacao, saldo_devedor

            ORDER BY saldo_devedor DESC

            LIMIT 10

        ) y

    ),



    (

        SELECT

        SUM(
            POWER(
                exposicao_cliente / total_carteira,
                2
            )
        )

        FROM

        (

            SELECT

            id_cliente,

            SUM(saldo_devedor) exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) a,


        (

            SELECT

            SUM(saldo_devedor) total_carteira

            FROM risco_credito.credito_operacoes

        ) b

    ),



    (

        SELECT

        SUM(saldo_devedor)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    ),



    (

        SELECT

        ROUND(

            SUM(saldo_devedor)

            /

            (

                SELECT SUM(saldo_devedor)

                FROM risco_credito.credito_operacoes

            )

            *

            100

        ,2)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    );



END;

$$;*/

/*SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'risco_credito'
AND table_name = 'credito_operacoes'
ORDER BY ordinal_position;*/

/*DROP FUNCTION risco_credito.atualizar_monitoramento_carteira();*/

/*CREATE OR REPLACE FUNCTION risco_credito.atualizar_monitoramento_carteira()

RETURNS VOID

LANGUAGE plpgsql

AS $$

DECLARE

    v_data_referencia DATE := CURRENT_DATE;

BEGIN


INSERT INTO risco_credito.monitoramento_carteira_diario
(

    data_referencia,
    quantidade_operacoes,
    quantidade_clientes,
    saldo_carteira,
    ticket_medio,
    saldo_inadimplente,
    percentual_inadimplencia,
    clientes_inadimplentes,
    maior_exposicao_cliente,
    concentracao_top10,
    hhi,
    exposicao_clientes_estrategicos,
    percentual_clientes_estrategicos

)


SELECT


    v_data_referencia,


    COUNT(DISTINCT co.id_operacao),


    COUNT(DISTINCT co.id_cliente),


    SUM(co.saldo_devedor),


    AVG(co.saldo_devedor),


    SUM(
        CASE
            WHEN co.dias_atraso > 90
            THEN co.saldo_devedor
            ELSE 0
        END
    ),


    ROUND(

        SUM(
            CASE
                WHEN co.dias_atraso > 90
                THEN co.saldo_devedor
                ELSE 0
            END
        )

        /

        NULLIF(SUM(co.saldo_devedor),0)

        *

        100

    ,2),



    COUNT(
        DISTINCT
        CASE
            WHEN co.dias_atraso > 90
            THEN co.id_cliente
        END
    ),



    (

        SELECT MAX(exposicao)

        FROM

        (

            SELECT

            id_cliente,

            SUM(saldo_devedor) AS exposicao

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) cli

    ),



    (

        SELECT ROUND(

            SUM(top10.saldo_devedor)

            /

            NULLIF(
                (
                    SELECT SUM(saldo_devedor)
                    FROM risco_credito.credito_operacoes
                )
            ,0)

            *

            100

        ,2)


        FROM

        (

            SELECT

            saldo_devedor

            FROM risco_credito.credito_operacoes

            ORDER BY saldo_devedor DESC

            LIMIT 10

        ) top10

    ),



    (

        SELECT

        SUM(
            POWER(
                exposicao_cliente / total_carteira,
                2
            )
        )

        FROM

        (

            SELECT

            id_cliente,

            SUM(saldo_devedor) AS exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) cli,


        (

            SELECT

            SUM(saldo_devedor) AS total_carteira

            FROM risco_credito.credito_operacoes

        ) total

    ),



    (

        SELECT

        SUM(saldo_devedor)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    ),



    (

        SELECT ROUND(

            SUM(saldo_devedor)

            /

            NULLIF(

                (
                    SELECT SUM(saldo_devedor)
                    FROM risco_credito.credito_operacoes
                )

            ,0)

            *

            100

        ,2)


        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    );



END;

$$;*/

/*SELECT 

    ROUND(

        SUM(top10.saldo_devedor)

        /

        NULLIF(

            (
                SELECT SUM(saldo_devedor)
                FROM risco_credito.credito_operacoes
            )

        ,0)

        *

        100

    ,2) AS concentracao_top10


FROM

(

    SELECT 

        co2.saldo_devedor

    FROM risco_credito.credito_operacoes co2

    ORDER BY co2.saldo_devedor DESC

    LIMIT 10

) AS top10;*/

/*SELECT

    ROUND(

        SUM(top10.exposicao_cliente)

        /

        NULLIF(

            (
                SELECT SUM(saldo_devedor)
                FROM risco_credito.credito_operacoes
            )

        ,0)

        *

        100

    ,2) AS concentracao_top10_clientes


FROM

(

    SELECT

        id_cliente,

        SUM(saldo_devedor) AS exposicao_cliente


    FROM risco_credito.credito_operacoes


    GROUP BY id_cliente


    ORDER BY exposicao_cliente DESC


    LIMIT 10


) AS top10;*/

/*CREATE OR REPLACE FUNCTION risco_credito.atualizar_monitoramento_carteira()

RETURNS void

LANGUAGE plpgsql

AS $$

DECLARE

    v_data_referencia DATE := CURRENT_DATE;


BEGIN


INSERT INTO risco_credito.monitoramento_carteira_diario
(

    data_referencia,

    quantidade_operacoes,

    quantidade_clientes,

    saldo_carteira,

    ticket_medio,

    saldo_inadimplente,

    percentual_inadimplencia,

    clientes_inadimplentes,

    maior_exposicao_cliente,

    concentracao_top10,

    hhi,

    exposicao_clientes_estrategicos,

    percentual_clientes_estrategicos

)



SELECT


    v_data_referencia,


    COUNT(DISTINCT id_operacao),


    COUNT(DISTINCT id_cliente),


    SUM(saldo_devedor),


    AVG(saldo_devedor),



    SUM(

        CASE

            WHEN dias_atraso > 90

            THEN saldo_devedor

            ELSE 0

        END

    ),



    ROUND(

        SUM(

            CASE

                WHEN dias_atraso > 90

                THEN saldo_devedor

                ELSE 0

            END

        )

        /

        NULLIF(SUM(saldo_devedor),0)

        *

        100

    ,2),



    COUNT(

        DISTINCT

        CASE

            WHEN dias_atraso > 90

            THEN id_cliente

        END

    ),



    (

        SELECT MAX(exposicao_cliente)

        FROM

        (

            SELECT

                id_cliente,

                SUM(saldo_devedor) AS exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) x

    ),



    (

        SELECT

        ROUND(

            SUM(exposicao_cliente)

            /

            NULLIF(

                (

                    SELECT SUM(saldo_devedor)

                    FROM risco_credito.credito_operacoes

                )

            ,0)

            *

            100

        ,2)


        FROM

        (

            SELECT

                id_cliente,

                SUM(saldo_devedor) AS exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

            ORDER BY exposicao_cliente DESC

            LIMIT 10

        ) top10

    ),



    (

        SELECT

        SUM(

            POWER(

                exposicao_cliente / total_carteira,

                2

            )

        )

        FROM

        (

            SELECT

                id_cliente,

                SUM(saldo_devedor) AS exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) clientes,


        (

            SELECT

                SUM(saldo_devedor) AS total_carteira

            FROM risco_credito.credito_operacoes

        ) carteira

    ),



    (

        SELECT SUM(saldo_devedor)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    ),



    (

        SELECT

        ROUND(

            SUM(saldo_devedor)

            /

            NULLIF(

                (

                    SELECT SUM(saldo_devedor)

                    FROM risco_credito.credito_operacoes

                )

            ,0)

            *

            100

        ,2)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    )


FROM risco_credito.credito_operacoes;



END;

$$;*/

/*SELECT risco_credito.atualizar_monitoramento_carteira();*/

/*SELECT *
FROM risco_credito.monitoramento_carteira_diario;*/

/*CREATE TABLE risco_credito.snapshot_carteira AS

SELECT

    *

FROM risco_credito.credito_operacoes;*/

/*SELECT COUNT(*)
FROM risco_credito.snapshot_carteira;*/

/*CREATE TABLE risco_credito.stress_cenarios
(
    id_cenario SERIAL PRIMARY KEY,

    nome_cenario VARCHAR(50),

    aumento_inadimplencia NUMERIC(10,2),

    descricao VARCHAR(200)

);*/

/*INSERT INTO risco_credito.stress_cenarios
(
    nome_cenario,
    aumento_inadimplencia,
    descricao
)

VALUES

(
    'Base',
    0,
    'Carteira atual sem alteração'
),

(
    'Moderado',
    20,
    'Aumento de 20% no volume inadimplente'
),

(
    'Severo',
    50,
    'Aumento de 50% no volume inadimplente'
),

(
    'Crítico',
    100,
    'Duplicação do volume inadimplente'
);*/

/*SELECT *
FROM risco_credito.stress_cenarios;*/

/*CREATE TABLE risco_credito.resultado_stress_carteira
(

    id_resultado SERIAL PRIMARY KEY,

    id_cenario INTEGER,

    data_referencia DATE,

    saldo_carteira NUMERIC(18,2),

    saldo_inadimplente_base NUMERIC(18,2),

    saldo_inadimplente_estressado NUMERIC(18,2),

    percentual_inadimplencia NUMERIC(10,2),

    aumento_percentual NUMERIC(10,2),

    CONSTRAINT fk_cenario

    FOREIGN KEY (id_cenario)

    REFERENCES risco_credito.stress_cenarios(id_cenario)

);*/

/*SELECT *
FROM risco_credito.resultado_stress_carteira;*/

/*INSERT INTO risco_credito.resultado_stress_carteira
(
    id_cenario,
    data_referencia,
    saldo_carteira,
    saldo_inadimplente_base,
    saldo_inadimplente_estressado,
    percentual_inadimplencia,
    aumento_percentual
)


SELECT

    sc.id_cenario,

    CURRENT_DATE,


    carteira.saldo_carteira,


    carteira.saldo_inadimplente,


    carteira.saldo_inadimplente
    *
    (
        1 + (sc.aumento_inadimplencia / 100)
    ),


    ROUND(

        (

            carteira.saldo_inadimplente
            *
            (
                1 + (sc.aumento_inadimplencia / 100)
            )

        )

        /

        carteira.saldo_carteira

        *

        100

    ,2),


    sc.aumento_inadimplencia



FROM risco_credito.stress_cenarios sc



CROSS JOIN

(

    SELECT

        SUM(saldo_devedor) AS saldo_carteira,


        SUM(

            CASE

                WHEN dias_atraso > 90

                THEN saldo_devedor

                ELSE 0

            END

        ) AS saldo_inadimplente


    FROM risco_credito.snapshot_carteira

) carteira;*/

/*SELECT *
FROM risco_credito.resultado_stress_carteira;*/

/*CREATE TABLE risco_credito.resultado_stress_segmento
(

    id_resultado SERIAL PRIMARY KEY,

    data_referencia DATE,

    segmento VARCHAR(50),

    saldo_carteira NUMERIC(18,2),

    saldo_inadimplente_base NUMERIC(18,2),

    percentual_inadimplencia_base NUMERIC(10,2),

    saldo_inadimplente_estressado NUMERIC(18,2),

    percentual_inadimplencia_estressado NUMERIC(10,2),

    impacto_financeiro NUMERIC(18,2)

);*/

/*SELECT *
FROM risco_credito.resultado_stress_segmento;*/

/*INSERT INTO risco_credito.resultado_stress_segmento
(
    data_referencia,

    segmento,

    saldo_carteira,

    saldo_inadimplente_base,

    percentual_inadimplencia_base,

    saldo_inadimplente_estressado,

    percentual_inadimplencia_estressado,

    impacto_financeiro
)


SELECT


    CURRENT_DATE,


    segmento,


    SUM(saldo_devedor) AS saldo_carteira,


    SUM(

        CASE

            WHEN dias_atraso > 90

            THEN saldo_devedor

            ELSE 0

        END

    ) AS saldo_inadimplente_base,



    ROUND(

        SUM(

            CASE

                WHEN dias_atraso > 90

                THEN saldo_devedor

                ELSE 0

            END

        )

        /

        NULLIF(SUM(saldo_devedor),0)

        *

        100

    ,2) AS percentual_inadimplencia_base,



    SUM(

        CASE

            WHEN dias_atraso > 90

            THEN saldo_devedor

            ELSE 0

        END

    )

    *

    2 AS saldo_inadimplente_estressado,



    ROUND(

        (

            SUM(

                CASE

                    WHEN dias_atraso > 90

                    THEN saldo_devedor

                    ELSE 0

                END

            )

            *

            2

        )

        /

        NULLIF(SUM(saldo_devedor),0)

        *

        100

    ,2) AS percentual_inadimplencia_estressado,



    SUM(

        CASE

            WHEN dias_atraso > 90

            THEN saldo_devedor

            ELSE 0

        END

    )



FROM risco_credito.snapshot_carteira


GROUP BY segmento;*/

/*SELECT *
FROM risco_credito.resultado_stress_segmento;*/

/*CREATE TABLE risco_credito.resultado_stress_rating
(

    id_resultado SERIAL PRIMARY KEY,

    data_referencia DATE,

    rating VARCHAR(10),

    saldo_carteira NUMERIC(18,2),

    saldo_inadimplente_base NUMERIC(18,2),

    percentual_inadimplencia_base NUMERIC(10,2),

    saldo_inadimplente_estressado NUMERIC(18,2),

    percentual_inadimplencia_estressado NUMERIC(10,2),

    impacto_financeiro NUMERIC(18,2)

);*/

/*SELECT *
FROM risco_credito.resultado_stress_rating;*/

/*INSERT INTO risco_credito.resultado_stress_rating
(
    data_referencia,

    rating,

    saldo_carteira,

    saldo_inadimplente_base,

    percentual_inadimplencia_base,

    saldo_inadimplente_estressado,

    percentual_inadimplencia_estressado,

    impacto_financeiro
)


SELECT


    CURRENT_DATE,


    rating,


    SUM(saldo_devedor) AS saldo_carteira,



    SUM(

        CASE

            WHEN dias_atraso > 90

            THEN saldo_devedor

            ELSE 0

        END

    ) AS saldo_inadimplente_base,



    ROUND(

        SUM(

            CASE

                WHEN dias_atraso > 90

                THEN saldo_devedor

                ELSE 0

            END

        )

        /

        NULLIF(SUM(saldo_devedor),0)

        *

        100

    ,2) AS percentual_inadimplencia_base,




    SUM(

        CASE

            WHEN dias_atraso > 90

            THEN saldo_devedor

            ELSE 0

        END

    )

    *

    2 AS saldo_inadimplente_estressado,




    ROUND(

        (

            SUM(

                CASE

                    WHEN dias_atraso > 90

                    THEN saldo_devedor

                    ELSE 0

                END

            )

            *

            2

        )

        /

        NULLIF(SUM(saldo_devedor),0)

        *

        100

    ,2) AS percentual_inadimplencia_estressado,




    SUM(

        CASE

            WHEN dias_atraso > 90

            THEN saldo_devedor

            ELSE 0

        END

    )



FROM risco_credito.snapshot_carteira


GROUP BY rating;*/

/*SELECT *
FROM risco_credito.resultado_stress_rating
ORDER BY 
    CASE rating
        WHEN 'AAA' THEN 1
        WHEN 'AA' THEN 2
        WHEN 'A' THEN 3
        WHEN 'BBB' THEN 4
        WHEN 'BB' THEN 5
        WHEN 'B' THEN 6
        WHEN 'CCC' THEN 7
    END;*/

/*CREATE TABLE risco_credito.painel_executivo_risco
(

    id_painel SERIAL PRIMARY KEY,

    data_referencia DATE,

    quantidade_operacoes INTEGER,

    quantidade_clientes INTEGER,

    saldo_carteira NUMERIC(18,2),

    ticket_medio NUMERIC(18,2),

    saldo_inadimplente NUMERIC(18,2),

    percentual_inadimplencia NUMERIC(10,2),

    clientes_inadimplentes INTEGER,

    maior_exposicao_cliente NUMERIC(18,2),

    concentracao_top10 NUMERIC(10,2),

    hhi NUMERIC(10,6),

    exposicao_clientes_estrategicos NUMERIC(18,2),

    percentual_clientes_estrategicos NUMERIC(10,2),

    data_processamento TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);*/

/*SELECT *
FROM risco_credito.painel_executivo_risco;*/

/*INSERT INTO risco_credito.painel_executivo_risco
(
    data_referencia,

    quantidade_operacoes,

    quantidade_clientes,

    saldo_carteira,

    ticket_medio,

    saldo_inadimplente,

    percentual_inadimplencia,

    clientes_inadimplentes,

    maior_exposicao_cliente,

    concentracao_top10,

    hhi,

    exposicao_clientes_estrategicos,

    percentual_clientes_estrategicos
)


SELECT


    CURRENT_DATE,


    COUNT(DISTINCT id_operacao),


    COUNT(DISTINCT id_cliente),


    SUM(saldo_devedor),


    AVG(saldo_devedor),



    SUM(

        CASE

            WHEN dias_atraso > 90

            THEN saldo_devedor

            ELSE 0

        END

    ),



    ROUND(

        SUM(

            CASE

                WHEN dias_atraso > 90

                THEN saldo_devedor

                ELSE 0

            END

        )

        /

        NULLIF(SUM(saldo_devedor),0)

        *

        100

    ,2),



    COUNT(

        DISTINCT

        CASE

            WHEN dias_atraso > 90

            THEN id_cliente

        END

    ),



    (

        SELECT MAX(exposicao_cliente)

        FROM

        (

            SELECT

            id_cliente,

            SUM(saldo_devedor) AS exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) x

    ),



    (

        SELECT

        ROUND(

            SUM(saldo_devedor)

            /

            (

                SELECT SUM(saldo_devedor)

                FROM risco_credito.credito_operacoes

            )

            *

            100

        ,2)

        FROM

        (

            SELECT saldo_devedor

            FROM risco_credito.credito_operacoes

            ORDER BY saldo_devedor DESC

            LIMIT 10

        ) y

    ),



    (

        SELECT

        SUM(

            POWER(

                exposicao_cliente / total_carteira,

                2

            )

        )

        FROM

        (

            SELECT

            id_cliente,

            SUM(saldo_devedor) exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) a,


        (

            SELECT

            SUM(saldo_devedor) total_carteira

            FROM risco_credito.credito_operacoes

        ) b

    ),



    (

        SELECT SUM(saldo_devedor)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    ),



    (

        SELECT

        ROUND(

            SUM(saldo_devedor)

            /

            (

                SELECT SUM(saldo_devedor)

                FROM risco_credito.credito_operacoes

            )

            *

            100

        ,2)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    ); */

/*TRUNCATE TABLE risco_credito.painel_executivo_risco;*/

/*INSERT INTO risco_credito.painel_executivo_risco
(
    data_referencia,
    quantidade_operacoes,
    quantidade_clientes,
    saldo_carteira,
    ticket_medio,
    saldo_inadimplente,
    percentual_inadimplencia,
    clientes_inadimplentes,
    maior_exposicao_cliente,
    concentracao_top10,
    hhi,
    exposicao_clientes_estrategicos,
    percentual_clientes_estrategicos
)

SELECT

    CURRENT_DATE,

    COUNT(DISTINCT id_operacao),

    COUNT(DISTINCT id_cliente),

    SUM(saldo_devedor),

    AVG(saldo_devedor),


    SUM(
        CASE
            WHEN dias_atraso > 90
            THEN saldo_devedor
            ELSE 0
        END
    ),


    ROUND(

        SUM(
            CASE
                WHEN dias_atraso > 90
                THEN saldo_devedor
                ELSE 0
            END
        )

        /

        NULLIF(SUM(saldo_devedor),0)

        *

        100

    ,2),


    COUNT(
        DISTINCT
        CASE
            WHEN dias_atraso > 90
            THEN id_cliente
        END
    ),


    (

        SELECT MAX(exposicao_cliente)

        FROM

        (

            SELECT

                id_cliente,

                SUM(saldo_devedor) AS exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) x

    ),


    (

        SELECT

            ROUND(

                SUM(saldo_devedor)

                /

                (

                    SELECT SUM(saldo_devedor)

                    FROM risco_credito.credito_operacoes

                )

                *

                100

            ,2)

        FROM

        (

            SELECT saldo_devedor

            FROM risco_credito.credito_operacoes

            ORDER BY saldo_devedor DESC

            LIMIT 10

        ) y

    ),


    (

        SELECT

            SUM(

                POWER(

                    exposicao_cliente / total_carteira,

                    2

                )

            )

        FROM

        (

            SELECT

                id_cliente,

                SUM(saldo_devedor) AS exposicao_cliente

            FROM risco_credito.credito_operacoes

            GROUP BY id_cliente

        ) a,


        (

            SELECT

                SUM(saldo_devedor) AS total_carteira

            FROM risco_credito.credito_operacoes

        ) b

    ),


    (

        SELECT SUM(saldo_devedor)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    ),


    (

        SELECT

            ROUND(

                SUM(saldo_devedor)

                /

                (

                    SELECT SUM(saldo_devedor)

                    FROM risco_credito.credito_operacoes

                )

                *

                100

            ,2)

        FROM risco_credito.credito_operacoes

        WHERE cliente_estrategico = TRUE

    )


FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.painel_executivo_risco;*/

/*CREATE TABLE risco_credito.parametros_pd_rating
(

    rating VARCHAR(10) PRIMARY KEY,

    pd_percentual NUMERIC(10,4),

    descricao VARCHAR(100)

);*/

/*INSERT INTO risco_credito.parametros_pd_rating
(
    rating,
    pd_percentual,
    descricao
)

VALUES

('AAA',0.20,'Risco muito baixo'),

('AA',0.50,'Risco baixo'),

('A',1.00,'Risco baixo-moderado'),

('BBB',2.50,'Risco moderado'),

('BB',5.00,'Risco moderado-alto'),

('B',15.00,'Alto risco'),

('CCC',35.00,'Risco muito alto');*/

/*SELECT *
FROM risco_credito.parametros_pd_rating
ORDER BY pd_percentual;*/

/*CREATE TABLE risco_credito.parametros_lgd
(

    id_lgd SERIAL PRIMARY KEY,

    cenario VARCHAR(50),

    lgd_percentual NUMERIC(10,2),

    descricao VARCHAR(150)

);*/

/*INSERT INTO risco_credito.parametros_lgd
(
    cenario,
    lgd_percentual,
    descricao
)

VALUES

(
'Base',
45.00,
'Recuperação esperada em cenário normal'
),

(
'Moderado',
60.00,
'Aumento das perdas por menor recuperação'
),

(
'Severo',
75.00,
'Cenário de baixa recuperação'
);*/

/*SELECT *
FROM risco_credito.parametros_lgd;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_ead_operacoes AS

SELECT

    id_operacao,

    id_cliente,

    grupo_economico,

    segmento,

    produto,

    rating,

    saldo_devedor,

    limite_credito,


    CASE

        WHEN limite_credito > saldo_devedor

        THEN limite_credito

        ELSE saldo_devedor

    END AS ead,


    CASE

        WHEN limite_credito > saldo_devedor

        THEN limite_credito - saldo_devedor

        ELSE 0

    END AS limite_nao_utilizado


FROM risco_credito.credito_operacoes;*/

/*SELECT *
FROM risco_credito.vw_ead_operacoes
LIMIT 20;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_expected_loss_operacoes AS

SELECT


    e.id_operacao,

    e.id_cliente,

    e.grupo_economico,

    e.segmento,

    e.produto,

    e.rating,


    e.ead,


    p.pd_percentual,


    l.lgd_percentual,


    ROUND(

        e.ead

        *

        (p.pd_percentual / 100)

        *

        (l.lgd_percentual / 100)

    ,2) AS perda_esperada,


    'Base' AS cenario_lgd


FROM risco_credito.vw_ead_operacoes e


LEFT JOIN risco_credito.parametros_pd_rating p

ON e.rating = p.rating


CROSS JOIN

(

    SELECT lgd_percentual

    FROM risco_credito.parametros_lgd

    WHERE cenario = 'Base'

) l;*/

/*SELECT *
FROM risco_credito.vw_expected_loss_operacoes
LIMIT 20;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_top_expected_loss_clientes AS

SELECT

    id_cliente,

    grupo_economico,

    segmento,

    rating,


    SUM(ead) AS exposicao_total,


    AVG(pd_percentual) AS pd_media,


    SUM(perda_esperada) AS perda_esperada,


    ROUND(

        SUM(perda_esperada)

        /

        (

            SELECT SUM(perda_esperada)

            FROM risco_credito.vw_expected_loss_operacoes

        )

        *

        100

    ,2) AS percentual_perda_carteira


FROM risco_credito.vw_expected_loss_operacoes


GROUP BY

    id_cliente,

    grupo_economico,

    segmento,

    rating


ORDER BY

    perda_esperada DESC

LIMIT 20;*/

/*SELECT *
FROM risco_credito.vw_top_expected_loss_clientes;*/

/*CREATE OR REPLACE VIEW risco_credito.vw_expected_loss_segmento_rating AS

SELECT

    segmento,

    rating,

    SUM(ead) AS exposicao_total,

    AVG(pd_percentual) AS pd_media,

    SUM(perda_esperada) AS perda_esperada,

    ROUND(

        SUM(perda_esperada)

        /

        (

            SELECT SUM(perda_esperada)

            FROM risco_credito.vw_expected_loss_operacoes

        )

        *100

    ,2) AS percentual_risco


FROM risco_credito.vw_expected_loss_operacoes


GROUP BY

    segmento,

    rating


ORDER BY

    perda_esperada DESC;*/

/*SELECT *
FROM risco_credito.vw_expected_loss_segmento_rating;*/