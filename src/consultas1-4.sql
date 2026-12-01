USE trabalhobd;

-- Q01
-- Versão 1 - Sem Índice
SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE acuracia >= 95;

-- Versão 2 - Índice Simples em Acurácia
CREATE INDEX idx_exp_acuracia ON EXPERIMENTO (acuracia);

SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE acuracia >= 95;

DROP INDEX idx_exp_acuracia ON EXPERIMENTO;

-- Versão 3 - Índice que Cobre a Consulta
CREATE INDEX idx_exp_acuracia_inicio ON EXPERIMENTO (acuracia, hora_inicio);

SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE acuracia >= 95;

DROP INDEX idx_exp_acuracia_inicio ON EXPERIMENTO;

-- Q02
-- Versão 1 - BETWEEN
SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE hora_inicio BETWEEN '2025-01-01 00:00:00' AND '2025-03-31 23:59:59';

-- Versão 2 - BETWEEN com índice em (hora_inicio, acurácia)
CREATE INDEX idx_exp_inicio_acuracia ON EXPERIMENTO (hora_inicio, acuracia);

SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE hora_inicio BETWEEN '2025-01-01 00:00:00' AND '2025-03-31 23:59:59';

DROP INDEX idx_exp_inicio_acuracia ON EXPERIMENTO;

-- Versão 3 - função sobre a coluna
SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE DATE(hora_inicio) BETWEEN '2025-01-01' AND '2025-03-31';

-- Q03
-- Versão 1 - JOIN explícito
SELECT e.id_experimento, e.acuracia, m.nome_modelo, m.versao
FROM EXPERIMENTO e
JOIN MODELO m ON e.id_modelo = m.id_modelo
WHERE m.framework = 'Framework A' AND e.acuracia >= 90;

-- Versão 2 - junção no WHERE
SELECT e.id_experimento, e.acuracia, m.nome_modelo, m.versao
FROM EXPERIMENTO e, MODELO m
WHERE e.id_modelo = m.id_modelo
  AND m.framework = 'Framework A'
  AND e.acuracia >= 90;

-- Versão 3 - consulta aninhada no FROM
SELECT e.id_experimento, e.acuracia, m.nome_modelo, m.versao
FROM EXPERIMENTO e
JOIN (SELECT id_modelo, nome_modelo, versao
      FROM MODELO
      WHERE framework = 'Framework A') m ON e.id_modelo = m.id_modelo
WHERE e.acuracia >= 90;

-- Q04
-- Versão 1 - JOIN explícito
SELECT e.id_experimento, e.acuracia, e.id_dataset
FROM EXPERIMENTO e
JOIN DATASET d ON e.id_dataset = d.id_dataset
WHERE d.quantidade_instancias > 900000 AND e.acuracia >= 99;

-- Versão 2 - subconsulta com IN
SELECT e.id_experimento, e.acuracia, e.id_dataset
FROM EXPERIMENTO e
WHERE e.acuracia >= 99
  AND e.id_dataset IN (SELECT d.id_dataset
                       FROM DATASET d
                       WHERE d.quantidade_instancias > 900000);

-- Versão 3 - subconsulta correlacionada com EXISTS
SELECT e.id_experimento, e.acuracia, e.id_dataset
FROM EXPERIMENTO e
WHERE e.acuracia >= 99
  AND EXISTS (SELECT 1
              FROM DATASET d
              WHERE d.id_dataset = e.id_dataset
                AND d.quantidade_instancias > 900000);
