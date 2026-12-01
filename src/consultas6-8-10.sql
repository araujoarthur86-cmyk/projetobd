USE trabalhobd;

SELECT e.id_experimento, m.nome_modelo, d.nome_dataset, e.acuracia
FROM EXPERIMENTO AS e
INNER JOIN MODELO AS m ON e.id_modelo = m.id_modelo
INNER JOIN DATASET AS d ON e.id_dataset = d.id_dataset
WHERE m.framework = 'Framework A'
  AND d.quantidade_instancias > 800000;

SELECT e.id_experimento, m.nome_modelo, d.nome_dataset, e.acuracia
FROM EXPERIMENTO AS e, MODELO AS m, DATASET AS d
WHERE e.id_modelo = m.id_modelo
  AND e.id_dataset = d.id_dataset
  AND m.framework = 'Framework A'
  AND d.quantidade_instancias > 800000;

SELECT DISTINCT p.cpf, p.nome
FROM PESQUISADOR AS p
INNER JOIN PARTICIPA AS pa ON p.cpf = pa.cpf
INNER JOIN EXPERIMENTO AS e ON pa.id_projeto = e.id_projeto
WHERE e.id_dataset = 10
  AND e.acuracia > 95;

SELECT p.cpf, p.nome
FROM PESQUISADOR AS p
WHERE p.cpf IN (
    SELECT pa.cpf
    FROM PARTICIPA AS pa
    INNER JOIN EXPERIMENTO AS e ON pa.id_projeto = e.id_projeto
    WHERE e.id_dataset = 10
      AND e.acuracia > 95
);

SELECT d.id_dataset, d.nome_dataset, d.quantidade_instancias,
       COUNT(*) AS quantidade_experimentos,
       AVG(TIMESTAMPDIFF(SECOND, e.hora_inicio, e.hora_fim)) AS tempo_medio
FROM DATASET AS d
INNER JOIN EXPERIMENTO AS e ON d.id_dataset = e.id_dataset
GROUP BY d.id_dataset, d.nome_dataset, d.quantidade_instancias;

WITH resultados AS (
    SELECT id_dataset,
           COUNT(*) AS quantidade_experimentos,
           AVG(TIMESTAMPDIFF(SECOND, hora_inicio, hora_fim)) AS tempo_medio
    FROM EXPERIMENTO
    GROUP BY id_dataset
)
SELECT d.id_dataset, d.nome_dataset, d.quantidade_instancias,
       r.quantidade_experimentos, r.tempo_medio
FROM DATASET AS d
INNER JOIN resultados AS r ON d.id_dataset = r.id_dataset;
