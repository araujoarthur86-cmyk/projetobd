-- CONSULTAS - Benchmark de Experimentos de ML (MySQL)
-- (LEMBRAR) Para comparar cada um, colocar EXPLAIN ANALYZE antes de cada SELECT

USE trabalhobd;

-- =====================================================================
-- 5. JUNÇÃO DE DUAS RELAÇÕES
-- Pesquisadores que coordenam pelo menos um projeto, sem repetição.


-- Versão A: JOIN com DISTINCT.
-- Junta as tabelas e elimina as repetições.
SELECT DISTINCT p.cpf, p.nome
FROM PESQUISADOR p
JOIN PARTICIPA pa ON pa.cpf = p.cpf
WHERE pa.funcao = 'Coordenador';

-- Versão B: EXISTS.
-- Verifica se há alguma coordenação para cada pesquisador.
-- Não usa JOIN explícito:
SELECT p.cpf, p.nome
FROM PESQUISADOR p
WHERE EXISTS (
    SELECT 1
    FROM PARTICIPA pa
    WHERE pa.cpf = p.cpf
      AND pa.funcao = 'Coordenador'
);

-- =====================================================================
-- 7. JUNÇÃO DE TRÊS RELAÇÕES, COM DUAS COMPARAÇÕES
-- Experimentos do Framework A com acurácia de pelo menos 90.


-- Versão A: filtros no WHERE.
SELECT e.id_experimento, m.nome_modelo, m.versao, d.nome_dataset, e.acuracia
FROM EXPERIMENTO e
JOIN MODELO m ON m.id_modelo = e.id_modelo
JOIN DATASET d ON d.id_dataset = e.id_dataset
WHERE m.framework = 'Framework A'
  AND e.acuracia >= 90;

-- Versão B: filtros em tabelas derivadas.
-- A escrita indica o filtro antes da junção, mas o otimizador pode reorganizar a execução.
SELECT e.id_experimento, m.nome_modelo, m.versao, d.nome_dataset, e.acuracia
FROM (SELECT * FROM EXPERIMENTO WHERE acuracia >= 90) e
JOIN (SELECT * FROM MODELO WHERE framework = 'Framework A') m
  ON m.id_modelo = e.id_modelo
JOIN DATASET d ON d.id_dataset = e.id_dataset;

-- =====================================================================
-- 9. FUNÇÃO DE AGREGAÇÃO SOBRE JUNÇÃO
-- Quantidade, média e máxima de acurácia por modelo no dataset 1.
-- OBS: No teste, as médias foram comparadas com 2 casas decimais.

-- Versão A: junta e depois agrupa (ordem lógica da escrita).
SELECT m.id_modelo, m.nome_modelo, m.versao, m.framework,
       COUNT(*) AS qtd,
       AVG(e.acuracia) AS media,
       MAX(e.acuracia) AS maxima
FROM MODELO m
JOIN EXPERIMENTO e ON e.id_modelo = m.id_modelo
WHERE e.id_dataset = 1
GROUP BY m.id_modelo, m.nome_modelo, m.versao, m.framework;

-- Versão B: agrupa os experimentos e depois junta com os modelos.
SELECT m.id_modelo, m.nome_modelo, m.versao, m.framework,
       r.qtd, r.media, r.maxima
FROM MODELO m
JOIN (
    SELECT id_modelo,
           COUNT(*) AS qtd,
           AVG(acuracia) AS media,
           MAX(acuracia) AS maxima
    FROM EXPERIMENTO
    WHERE id_dataset = 1
    GROUP BY id_modelo
) r ON r.id_modelo = m.id_modelo;