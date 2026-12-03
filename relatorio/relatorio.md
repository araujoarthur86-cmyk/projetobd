**Universidade Federal de Minas Gerais — ICEx — Departamento de Ciência da Computação**

# TP2 de Introdução a Banco de Dados
## BD para Benchmark de experimentos em Machine Learning e IA

**Grupo 15:** Arthur Araújo Emídio (2025050970), Flávia Oliveira da Silva e Rafael Ramaldes Nacif de Oliveira (2025087777).

## 1. Resumo

Neste trabalho, apresentamos um banco de dados relacional para registrar e consultar experimentos de aprendizado de máquina realizados em projetos de pesquisa, com foco na classificação de imagens. A partir do modelo entidade-relacionamento, chegamos a um esquema relacional com oito relações, que associam os experimentos aos modelos, conjuntos de dados, projetos e equipes envolvidos. Para a análise experimental, geramos uma carga sintética de 500 mil experimentos e comparamos diferentes implementações de dez consultas SQL no MySQL. Com os tempos de execução e os planos obtidos, observamos ganhos de desempenho com o uso de índices compostos e a agregação antes da junção, além de casos em que diferentes formulações SQL produziram o mesmo plano de execução.

## 2. Objetivo

Nosso objetivo é reunir informações que permitam consultar e comparar experimentos registrados em projetos de pesquisa, identificando os modelos e conjuntos de dados utilizados, a acurácia obtida, o tempo de processamento e os pesquisadores envolvidos. No TP2, também buscamos comparar diferentes formas de implementação das mesmas consultas e compreender como essas escolhas influenciam seus tempos de execução.

## 3. Modelagem Conceitual

### Análise do mini-mundo e levantamento de requisitos

Para definir o mini-mundo, consideramos as atividades de pesquisa em aprendizado de máquina. Pesquisadores se vinculam a laboratórios e podem participar de projetos. Cada projeto pode reunir vários experimentos, e cada experimento registra os horários de início e término, a acurácia obtida, o modelo e o conjunto de dados utilizados. Um mesmo modelo ou conjunto de dados pode aparecer em vários experimentos. Nosso sistema se limita a registrar e consultar essas informações; não executa o treinamento dos modelos.

### Modelo entidade-relacionamento

No modelo conceitual, representamos seis entidades: LABORATÓRIO, PESQUISADOR, PROJETO, MODELO, DATASET e EXPERIMENTO. Relacionamos PESQUISADOR e PROJETO a LABORATÓRIO. Um PROJETO pode reunir vários EXPERIMENTOS, enquanto cada EXPERIMENTO pertence a um único PROJETO. Cada EXPERIMENTO também utiliza um MODELO e um DATASET, que podem aparecer em outras execuções. Para relacionar PESQUISADOR e PROJETO, usamos PARTICIPA, um relacionamento M:N que registra a função de cada pesquisador no projeto.

Também representamos a área de pesquisa de PESQUISADOR como um atributo multivalorado. O tempo de processamento de EXPERIMENTO é derivado dos horários de início e término. Esses pontos aparecem no diagrama ER e orientam o mapeamento relacional da próxima seção. O diagrama ER foi apresentado na entrega da etapa de modelagem conceitual e também está disponível no repositório do projeto.

## 4. Projeto Lógico

### Mapeamento para o esquema relacional

A partir do modelo ER, mapeamos cada entidade para uma relação. As áreas de pesquisa dos pesquisadores formam `AREA_PESQUISA`. Para representar o relacionamento M:N entre pesquisadores e projetos, criamos `PARTICIPA`, que também registra a função de cada pesquisador no projeto. No esquema abaixo, sublinhamos os atributos que compõem cada chave primária.

$$
\begin{aligned}
&\mathrm{LABORATORIO}(\underline{\mathrm{id\_laboratorio}},\,\mathrm{nome\_laboratorio},\,\mathrm{localizacao}) \\
&\mathrm{MODELO}(\underline{\mathrm{id\_modelo}},\,\mathrm{nome\_modelo},\,\mathrm{versao},\,\mathrm{framework}) \\
&\mathrm{DATASET}(\underline{\mathrm{id\_dataset}},\,\mathrm{nome\_dataset},\,\mathrm{tamanho},\,\mathrm{quantidade\_instancias}) \\
&\mathrm{PESQUISADOR}(\underline{\mathrm{cpf}},\,\mathrm{nome},\,\mathrm{email},\,\mathrm{sala},\,\mathrm{id\_laboratorio}) \\
&\mathrm{PROJETO}(\underline{\mathrm{id\_projeto}},\,\mathrm{titulo},\,\mathrm{descricao},\,\mathrm{financiador},\,\\[-1pt] &\quad \mathrm{data\_inicio},\,\mathrm{id\_laboratorio}) \\
&\mathrm{AREA\_PESQUISA}(\underline{\mathrm{cpf\_pesquisador}},\,\underline{\mathrm{area\_pesquisa}}) \\
&\mathrm{PARTICIPA}(\underline{\mathrm{cpf}},\,\underline{\mathrm{id\_projeto}},\,\mathrm{funcao}) \\
&\mathrm{EXPERIMENTO}(\underline{\mathrm{id\_experimento}},\,\mathrm{hora\_inicio},\,\mathrm{hora\_fim},\,\mathrm{acuracia},\,\\[-1pt] &\quad \mathrm{id\_projeto},\,\mathrm{id\_modelo},\,\mathrm{id\_dataset})
\end{aligned}
$$

### Normalização e atributo derivado

Na revisão da normalização, verificamos que cada linha de `AREA_PESQUISA` associa um pesquisador a uma única área, mantendo os valores atômicos (1FN). Em `PARTICIPA`, a função depende do par pesquisador-projeto (2FN). Nas relações com chave primária simples, não há dependências parciais em relação a essa chave. Considerando as dependências funcionais do mini-mundo, não identificamos dependências transitivas entre atributos não-chave, então consideramos que o esquema atende à 3FN. A duração de cada experimento é calculada pela diferença entre os horários de término e início.

### Restrições de integridade

Na notação utilizada em sala de aula, indicamos com $b$ o bloqueio da exclusão e com $p$ a propagação da exclusão:

$$
\begin{aligned}
\mathrm{PESQUISADOR}[\mathrm{id\_laboratorio}] &\xrightarrow{b} \mathrm{LABORATORIO}[\mathrm{id\_laboratorio}] \\
\mathrm{PROJETO}[\mathrm{id\_laboratorio}] &\xrightarrow{b} \mathrm{LABORATORIO}[\mathrm{id\_laboratorio}] \\
\mathrm{AREA\_PESQUISA}[\mathrm{cpf\_pesquisador}] &\xrightarrow{p} \mathrm{PESQUISADOR}[\mathrm{cpf}] \\
\mathrm{PARTICIPA}[\mathrm{cpf}] &\xrightarrow{p} \mathrm{PESQUISADOR}[\mathrm{cpf}] \\
\mathrm{PARTICIPA}[\mathrm{id\_projeto}] &\xrightarrow{b} \mathrm{PROJETO}[\mathrm{id\_projeto}] \\
\mathrm{EXPERIMENTO}[\mathrm{id\_projeto}] &\xrightarrow{p} \mathrm{PROJETO}[\mathrm{id\_projeto}] \\
\mathrm{EXPERIMENTO}[\mathrm{id\_modelo}] &\xrightarrow{b} \mathrm{MODELO}[\mathrm{id\_modelo}] \\
\mathrm{EXPERIMENTO}[\mathrm{id\_dataset}] &\xrightarrow{b} \mathrm{DATASET}[\mathrm{id\_dataset}]
\end{aligned}
$$

No SQL, definimos os atributos como obrigatórios (`NOT NULL`) e estabelecemos que o nome do laboratório, o e-mail do pesquisador e a combinação de nome, versão e framework do modelo devem ser únicos. Também exigimos que o tamanho do dataset e a quantidade de instâncias sejam positivos, que a acurácia fique entre 0 e 100 e que o horário de término seja igual ou posterior ao de início.

## 5. Projeto Físico e Implementação

### Esquema físico e carga de dados

Para montar o esquema físico, partimos do esquema relacional da seção anterior e o traduzimos para SQL em `trabalhobd.sql`. No arquivo definimos oito relações, suas chaves primárias e estrangeiras, além das restrições de domínio e unicidade. Para gerar a carga, usamos `src/gerar_dados.py`; o script fixa a semente aleatória em 42 e grava os comandos de inserção em `dados.sql`, em blocos de até mil registros. Para cada experimento, a acurácia é gerada entre 50 e 99,99 e a duração varia de 1 a 600 minutos. As informações de desempenho dos modelos são sintéticas e não representam medições de treinamentos reais. Com essa carga, os experimentos ficam associados aos modelos, conjuntos de dados e projetos, e também são gerados pesquisadores, participações e áreas de pesquisa.

| Relação | Registros |
|---|---:|
| LABORATORIO | 28 |
| PESQUISADOR | 300 |
| AREA_PESQUISA | 593 |
| PROJETO | 150 |
| PARTICIPA | 827 |
| MODELO | 60 |
| DATASET | 40 |
| EXPERIMENTO | 500.000 |

Conferimos essas contagens diretamente no esquema `trabalhobd`, usando o MySQL 8.0.46.

### Implementação

Dividimos a implementação das consultas entre os integrantes: Rafael ficou responsável pela geração da carga sintética e pelas consultas 1 a 4; Flávia, pelas consultas 5, 7 e 9; e Arthur, pelas consultas 6, 8 e 10. Os scripts de criação e carga do banco, as consultas SQL, os resultados completos em CSV e as medições individuais estão disponíveis como material complementar no [repositório do projeto](https://github.com/araujoarthur86-cmyk/projetobd).

## 6. Análise Experimental

### Metodologia experimental

Realizamos as medições no MySQL em máquinas locais distintas, e fizemos e atribuimos resultados de cada um em uma [planilha](https://docs.google.com/spreadsheets/d/1KyaLLIK7oMdn8s714rMBC_VckievQ2A1/edit?gid=1975701774#gid=1975701774) que calcula a média de tempo total. Para Q05, Q07 e Q09, geramos novamente a carga com o script do projeto e utilizamos um esquema temporário, descartado ao final dos testes. Para as demais consultas, utilizamos as medições das campanhas anteriores, sem alterar os resultados registrados.

Para cada implementação, realizamos uma execução de aquecimento e cinco medições oficiais, utilizando o `PROFILING` do MySQL e os tempos obtidos por `SHOW PROFILES`. Executamos as consultas completas, sem `LIMIT`, e verificamos a equivalência dos resultados pelo conteúdo das linhas, independentemente de sua ordem. Nas campanhas de Q05, Q07 e Q09 e de Q06, Q08 e Q10, essa comparação também considerou a multiplicidade das linhas. Os índices adicionais de Q01 e Q02 foram removidos após os testes correspondentes.

Calculamos a média aritmética das cinco medições, sem excluir valores mais altos, e apresentamos os tempos em milissegundos, arredondados a três casas decimais. Utilizamos `EXPLAIN` para interpretar os planos de execução. Como as medições foram realizadas em campanhas distintas, comparamos as versões de uma mesma consulta, e não os tempos absolutos entre consultas diferentes.

### Consultas e resultados

Dividimos as dez consultas em duas de seleção e projeção (Q01–Q02), três junções de duas relações (Q03–Q05), três junções de três ou mais relações (Q06–Q08) e duas agregações sobre junção (Q09–Q10). Cada consulta possui pelo menos duas versões. Apresentamos três registros de exemplo de cada resultado, selecionados pelo identificador, além da quantidade total de linhas retornadas e da interpretação dos planos. Os tempos médios estão reunidos na tabela ao final desta seção.

#### Consulta 01 — Experimentos de alta acurácia

**Categoria e especificação:** seleção e projeção. Listar o identificador, o horário de início e a acurácia dos experimentos com acurácia maior ou igual a 95.

```sql
-- SELECT utilizado nas três versões
SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE acuracia >= 95;
```

A: sem índice adicional. B e C: respectivamente, criamos cada índice antes de executar o `SELECT` e o removemos após as medições da respectiva versão.

```sql
-- B
CREATE INDEX idx_exp_acuracia ON EXPERIMENTO (acuracia);
-- Executar o SELECT e medir antes de remover o índice.
DROP INDEX idx_exp_acuracia ON EXPERIMENTO;
-- C
CREATE INDEX idx_exp_acuracia_inicio ON EXPERIMENTO (acuracia, hora_inicio);
-- Executar o SELECT e medir antes de remover o índice.
DROP INDEX idx_exp_acuracia_inicio ON EXPERIMENTO;
```

**Resultado:** 49.728 registros, com resultados equivalentes entre as versões testadas.

| id_experimento | hora_inicio | acuracia |
|---:|---|---:|
| 19 | 2024-02-28 07:00:00 | 95,23 |
| 27 | 2024-03-21 13:21:08 | 95,55 |
| 51 | 2025-01-26 14:55:26 | 98,18 |

**Análise:** A percorreu a tabela. B usou o índice simples de acurácia, mas ainda precisou buscar `hora_inicio` na tabela, o que pode explicar o aumento do tempo médio. C obteve os atributos selecionados pelo próprio índice composto e reduziu a média em 75,0% em relação a A.

#### Consulta 02 — Experimentos iniciados em um período

**Categoria e especificação:** seleção e projeção. Listar o identificador, o horário de início e a acurácia dos experimentos iniciados entre 1º de janeiro e 31 de março de 2025.

```sql
-- Versões A e B
SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE hora_inicio BETWEEN '2025-01-01 00:00:00' AND '2025-03-31 23:59:59';

-- Versão C
SELECT id_experimento, hora_inicio, acuracia
FROM EXPERIMENTO
WHERE DATE(hora_inicio) BETWEEN '2025-01-01' AND '2025-03-31';
```

A e C: sem índice adicional. Para B, criamos o índice abaixo antes do `SELECT` e o removemos após a medição.

```sql
CREATE INDEX idx_exp_inicio_acuracia ON EXPERIMENTO (hora_inicio, acuracia);
-- Executar o SELECT e medir antes de remover o índice.
DROP INDEX idx_exp_inicio_acuracia ON EXPERIMENTO;
```

**Resultado:** 61.833 registros, com resultados equivalentes entre as versões testadas.

| id_experimento | hora_inicio | acuracia |
|---:|---|---:|
| 33 | 2025-01-09 07:49:13 | 83,18 |
| 42 | 2025-03-12 18:38:20 | 82,72 |
| 51 | 2025-01-26 14:55:26 | 98,18 |

**Análise:** B usou acesso por intervalo (`range`) no índice composto e reduziu a média em 82,3% em relação a A. A e C percorreram a tabela. Como C também foi executada sem índice adicional, a comparação não permite atribuir a varredura exclusivamente ao uso de `DATE()`.

#### Consulta 03 — Resultados por framework

**Categoria e especificação:** junção de duas relações. Listar identificador e acurácia do experimento, nome e versão do modelo, para o Framework A e acurácia maior ou igual a 90.

```sql
-- A: junção explícita
SELECT e.id_experimento, e.acuracia, m.nome_modelo, m.versao
FROM EXPERIMENTO e
JOIN MODELO m ON e.id_modelo = m.id_modelo
WHERE m.framework = 'Framework A' AND e.acuracia >= 90;

-- B: junção no WHERE
SELECT e.id_experimento, e.acuracia, m.nome_modelo, m.versao
FROM EXPERIMENTO e, MODELO m
WHERE e.id_modelo = m.id_modelo
  AND m.framework = 'Framework A'
  AND e.acuracia >= 90;

-- C: consulta aninhada no FROM
SELECT e.id_experimento, e.acuracia, m.nome_modelo, m.versao
FROM EXPERIMENTO e
JOIN (SELECT id_modelo, nome_modelo, versao
      FROM MODELO
      WHERE framework = 'Framework A') m ON e.id_modelo = m.id_modelo
WHERE e.acuracia >= 90;
```

**Resultado:** 20.112 registros, com resultados equivalentes entre as versões testadas.

| id_experimento | acuracia | nome_modelo | versao |
|---:|---:|---|---|
| 43 | 90,82 | Máquina de Vetores | 2.0 |
| 62 | 90,41 | Árvore de Decisão | 1.0 |
| 114 | 94,60 | Vizinho Mais Próximo | 1.1 |

**Análise:** As três versões utilizaram os mesmos índices (`nome_modelo` e `id_modelo`) e apresentaram planos equivalentes. A e B tiveram médias próximas; as primeiras medições mais altas de C elevaram sua média. Não identificamos vantagem estrutural de uma sintaxe sobre as demais.

#### Consulta 04 — Experimentos de alta acurácia em datasets grandes

**Categoria e especificação:** junção de duas relações. Listar identificador, acurácia e dataset dos experimentos com acurácia maior ou igual a 99, cujo dataset possui mais de 900.000 instâncias.

```sql
-- A: junção explícita
SELECT e.id_experimento, e.acuracia, e.id_dataset
FROM EXPERIMENTO e
JOIN DATASET d ON e.id_dataset = d.id_dataset
WHERE d.quantidade_instancias > 900000 AND e.acuracia >= 99;

-- B: subconsulta com IN
SELECT e.id_experimento, e.acuracia, e.id_dataset
FROM EXPERIMENTO e
WHERE e.acuracia >= 99
  AND e.id_dataset IN (
      SELECT d.id_dataset
      FROM DATASET d
      WHERE d.quantidade_instancias > 900000
  );

-- C: subconsulta correlacionada com EXISTS
SELECT e.id_experimento, e.acuracia, e.id_dataset
FROM EXPERIMENTO e
WHERE e.acuracia >= 99
  AND EXISTS (
      SELECT 1
      FROM DATASET d
      WHERE d.id_dataset = e.id_dataset
        AND d.quantidade_instancias > 900000
  );
```

**Resultado:** 1.758 registros, com resultados equivalentes entre as versões testadas.

| id_experimento | acuracia | id_dataset |
|---:|---:|---:|
| 153 | 99,58 | 14 |
| 613 | 99,24 | 5 |
| 620 | 99,37 | 10 |

**Análise:** Os três planos foram iguais: o MySQL percorreu `DATASET` e acessou `EXPERIMENTO` pelo índice `id_dataset`. As pequenas diferenças entre as médias são compatíveis com a variação dos tempos de execução.

#### Consulta 05 — Pesquisadores coordenadores de projetos

**Categoria e especificação:** junção de duas relações. Listar CPF e nome dos pesquisadores que coordenam pelo menos um projeto.

```sql
-- A: JOIN com DISTINCT
SELECT DISTINCT p.cpf, p.nome
FROM PESQUISADOR p
JOIN PARTICIPA pa ON pa.cpf = p.cpf
WHERE pa.funcao = 'Coordenador';

-- B: EXISTS
SELECT p.cpf, p.nome
FROM PESQUISADOR p
WHERE EXISTS (
    SELECT 1
    FROM PARTICIPA pa
    WHERE pa.cpf = p.cpf
      AND pa.funcao = 'Coordenador'
);
```

**Resultado:** 159 registros, com resultados equivalentes entre as versões testadas.

| cpf | nome |
| --- | --- |
| 10000000000 | Pesquisador 1 |
| 10000000003 | Pesquisador 4 |
| 10000000008 | Pesquisador 9 |

**Análise:** As duas versões percorreram `PARTICIPA` e acessaram `PESQUISADOR` pela chave primária. A utilizou uma tabela temporária para o `DISTINCT`; B materializou a subconsulta. A média de B foi maior, mas a diferença foi influenciada por uma medição de aproximadamente 3 ms. Como os demais tempos foram inferiores a 1 ms, não podemos afirmar uma vantagem estável de A.

#### Consulta 06 — Experimentos por modelo e dataset

**Categoria e especificação:** junção de três relações. Listar identificador e acurácia do experimento, nome do modelo e nome do dataset, para experimentos do Framework A em datasets com mais de 800.000 instâncias.

```sql
-- A: junções explícitas
SELECT e.id_experimento, m.nome_modelo, d.nome_dataset, e.acuracia
FROM EXPERIMENTO AS e
INNER JOIN MODELO AS m ON e.id_modelo = m.id_modelo
INNER JOIN DATASET AS d ON e.id_dataset = d.id_dataset
WHERE m.framework = 'Framework A'
  AND d.quantidade_instancias > 800000;

-- B: junção no WHERE
SELECT e.id_experimento, m.nome_modelo, d.nome_dataset, e.acuracia
FROM EXPERIMENTO AS e, MODELO AS m, DATASET AS d
WHERE e.id_modelo = m.id_modelo
  AND e.id_dataset = d.id_dataset
  AND m.framework = 'Framework A'
  AND d.quantidade_instancias > 800000;
```

**Resultado:** 27.107 registros, com resultados equivalentes entre as versões testadas.

| id_experimento | nome_modelo | nome_dataset | acuracia |
|---:|---|---|---:|
| 42 | Máquina de Vetores | Imagens de Carros v3 | 82,72 |
| 43 | Máquina de Vetores | Imagens de Casas v4 | 90,82 |
| 57 | Vizinho Mais Próximo | Imagens de Carros v2 | 85,59 |

**Análise:** Os planos de A e B foram iguais. O MySQL usou os índices `nome_modelo` e `id_modelo`, além da chave primária de `DATASET`. Embora B tenha apresentado média 27,7% maior, não podemos atribuir essa diferença à forma de escrita da junção com base nos planos obtidos.

#### Consulta 07 — Experimentos de alta acurácia por framework e dataset

**Categoria e especificação:** junção de três relações. Listar experimentos do Framework A com acurácia de pelo menos 90, incluindo identificador, nome e versão do modelo, nome do dataset e acurácia.

```sql
-- A: filtros no WHERE
SELECT e.id_experimento, m.nome_modelo, m.versao, d.nome_dataset, e.acuracia
FROM EXPERIMENTO e
JOIN MODELO m ON m.id_modelo = e.id_modelo
JOIN DATASET d ON d.id_dataset = e.id_dataset
WHERE m.framework = 'Framework A'
  AND e.acuracia >= 90;

-- B: filtros em tabelas derivadas
SELECT e.id_experimento, m.nome_modelo, m.versao, d.nome_dataset, e.acuracia
FROM (SELECT * FROM EXPERIMENTO WHERE acuracia >= 90) e
JOIN (SELECT * FROM MODELO WHERE framework = 'Framework A') m
  ON m.id_modelo = e.id_modelo
JOIN DATASET d ON d.id_dataset = e.id_dataset;
```

**Resultado:** 20.112 registros, com resultados equivalentes entre as versões testadas.

| id_experimento | nome_modelo | versao | nome_dataset | acuracia |
| --- | --- | --- | --- | --- |
| 43 | Máquina de Vetores | 2.0 | Imagens de Casas v4 | 90,82 |
| 62 | Árvore de Decisão | 1.0 | Imagens de Cachorros v1 | 90,41 |
| 114 | Vizinho Mais Próximo | 1.1 | Imagens de Cachorros v1 | 94,60 |

**Análise:** As duas versões apresentaram o mesmo plano, utilizando os índices `nome_modelo` e `id_modelo` e a chave primária de `DATASET`. A diferença entre as médias foi de aproximadamente 0,2%, compatível com a variação das medições. A escrita dos filtros em subconsultas não produziu uma mudança no plano observado.

#### Consulta 08 — Pesquisadores em projetos com experimentos selecionados

**Categoria e especificação:** junção de três relações. Listar CPF e nome dos pesquisadores que participam de projetos com experimentos no dataset 10 e acurácia maior que 95.

```sql
-- A: junções com DISTINCT
SELECT DISTINCT p.cpf, p.nome
FROM PESQUISADOR AS p
INNER JOIN PARTICIPA AS pa ON p.cpf = pa.cpf
INNER JOIN EXPERIMENTO AS e ON pa.id_projeto = e.id_projeto
WHERE e.id_dataset = 10
  AND e.acuracia > 95;

-- B: subconsulta com IN
SELECT p.cpf, p.nome
FROM PESQUISADOR AS p
WHERE p.cpf IN (
    SELECT pa.cpf
    FROM PARTICIPA AS pa
    INNER JOIN EXPERIMENTO AS e ON pa.id_projeto = e.id_projeto
    WHERE e.id_dataset = 10
      AND e.acuracia > 95
);
```

**Resultado:** 278 registros, com resultados equivalentes entre as versões testadas.

| cpf | nome |
|---|---|
| 10000000000 | Pesquisador 1 |
| 10000000001 | Pesquisador 2 |
| 10000000002 | Pesquisador 3 |

**Análise:** A utilizou o índice `id_dataset` em `EXPERIMENTO`, o índice `id_projeto` em `PARTICIPA` e a chave primária de `PESQUISADOR`, além de uma tabela temporária para o `DISTINCT`. B materializou a subconsulta de `IN` e utilizou uma chave automática para a comparação. Sua média foi 20,9% menor nesta campanha.

#### Consulta 09 — Desempenho dos modelos no dataset 1

**Categoria e especificação:** agregação sobre junção de duas relações. Para cada modelo com experimentos no dataset 1, apresentar a quantidade de experimentos, a acurácia média e a acurácia máxima.

```sql
-- A: junta e depois agrupa
SELECT m.id_modelo, m.nome_modelo, m.versao, m.framework,
       COUNT(*) AS qtd,
       AVG(e.acuracia) AS media,
       MAX(e.acuracia) AS maxima
FROM MODELO m
JOIN EXPERIMENTO e ON e.id_modelo = m.id_modelo
WHERE e.id_dataset = 1
GROUP BY m.id_modelo, m.nome_modelo, m.versao, m.framework;

-- B: agrega os experimentos e depois junta com os modelos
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
```

**Resultado:** 60 registros, com resultados equivalentes entre as versões testadas.

| id_modelo | nome_modelo | versao | framework | qtd | media | maxima |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Regressão Logística | 2.0 | Framework D | 228 | 75,491053 | 99,95 |
| 2 | Rede Neural | 2.0 | Framework A | 205 | 74,039366 | 99,23 |
| 3 | Floresta Aleatória | 2.0 | Framework C | 212 | 73,945142 | 99,98 |

**Análise:** A acessou `EXPERIMENTO` pelo índice `id_dataset`, buscou `MODELO` pela chave primária e agrupou os resultados com uma tabela temporária. B materializou a agregação dos experimentos e a associou a `MODELO` por uma chave automática. A média de B foi 33,7% menor, embora uma das suas medições tenha sido mais alta que as demais.

#### Consulta 10 — Experimentos agregados por dataset

**Categoria e especificação:** agregação sobre junção de duas relações. Para cada dataset com experimentos, apresentar identificador, nome, quantidade de instâncias, número de experimentos e duração média em segundos.

```sql
-- A: junção seguida de agregação
SELECT d.id_dataset, d.nome_dataset, d.quantidade_instancias,
       COUNT(*) AS quantidade_experimentos,
       AVG(TIMESTAMPDIFF(SECOND, e.hora_inicio, e.hora_fim)) AS tempo_medio
FROM DATASET AS d
INNER JOIN EXPERIMENTO AS e ON d.id_dataset = e.id_dataset
GROUP BY d.id_dataset, d.nome_dataset, d.quantidade_instancias;

-- B: pré-agregação com WITH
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
```

**Resultado:** 40 registros, com resultados equivalentes entre as versões testadas.

| id_dataset | nome_dataset | quantidade_instancias | quantidade_experimentos | tempo_medio (s) |
|---:|---|---:|---:|---:|
| 1 | Imagens de Gatos v1 | 70.403 | 12.521 | 17.898,8899 |
| 2 | Imagens de Cachorros v1 | 989.712 | 12.405 | 18.086,0992 |
| 3 | Imagens de Flores v1 | 753.787 | 12.608 | 18.019,1783 |

**Análise:** A leu `DATASET`, acessou `EXPERIMENTO` pelo índice `id_dataset` e utilizou uma tabela temporária para agrupar. B materializou a agregação por dataset e associou o resultado a `DATASET` por uma chave automática. A pré-agregação reduziu a quantidade de registros envolvidos na junção posterior, e B teve média 67,1% menor. Uma das medições de A (5.184,975 ms) foi mais alta que as demais e foi mantida no cálculo da média. A coluna `tempo_medio` representa a duração dos experimentos em segundos, não o tempo de execução do SQL.

### Consolidação dos resultados

| Consulta | A (ms) | B (ms) | C (ms) |
|---|---:|---:|---:|
| Q01 | 77,255 | 151,153 | **19,292** |
| Q02 | 210,114 | **37,289** | 164,611 |
| Q03 | **146,429** | 149,174 | 180,676 |
| Q04 | **112,995** | 114,308 | 117,415 |
| Q05 | **0,685** | 1,183 | — |
| Q06 | **212,421** | 271,273 | — |
| Q07 | **214,502** | 215,026 | — |
| Q08 | 28,412 | **22,464** | — |
| Q09 | 43,840 | **29,084** | — |
| Q10 | 2.566,476 | **845,069** | — |

Os valores em negrito indicam a menor média observada em cada consulta. Em Q01 e Q02, os índices compostos apresentaram os maiores ganhos em relação à versão A. Em Q09 e Q10, a agregação antes da junção também reduziu os tempos médios. Já em Q03, Q04, Q06 e Q07, diferentes formas de escrita resultaram em planos iguais ou equivalentes. Nesses casos, as diferenças observadas não são suficientes para estabelecer uma vantagem da sintaxe utilizada.

## 7. Conclusão

Ao longo do trabalho, conseguimos aplicar os conhecimentos da disciplina desde a definição do mini-mundo até a criação do banco de dados e a comparação das consultas. A carga sintética permitiu observar diferenças de desempenho entre as implementações, sem depender da obtenção de dados de experimentos reais de aprendizado de máquina.

Nas consultas Q01 e Q02, os índices compostos reduziram os tempos médios em 75,0% e 82,3%, respectivamente, em relação à versão A. Por outro lado, o índice simples da Q01 apresentou uma média maior que a varredura da tabela. Também observamos ganhos com a agregação antes da junção nas consultas Q09 e Q10, com reduções de 33,7% e 67,1%. Em outras consultas, o MySQL produziu o mesmo plano de execução para diferentes formas de escrita, o que mostrou a importância de considerar o otimizador ao comparar as implementações.

Os resultados estão relacionados à carga sintética e às condições em que as consultas foram executadas. As cinco medições permitem comparar as médias observadas, mas não eliminar as variações de execução. Consideramos que o trabalho nos permitiu compreender melhor a relação entre a modelagem de um banco de dados, a elaboração das consultas e seu desempenho.

## 8. Autoavaliação do grupo

Desde a formação do grupo, buscamos definir uma temática que atendesse às especificações do TP sem deixar de lado a originalidade. A partir das discussões iniciais, decidimos modelar o conceito de benchmarks de modelos de IA dentro do contexto acadêmico. Durante o levantamento de requisitos, reunimos as ideias dos integrantes e utilizamos o conteúdo das aulas como base para a elaboração do diagrama ER.

No projeto lógico, percebemos que o mapeamento do diagrama para o esquema relacional exigia cuidado para manter as restrições do modelo original. Por isso, dividimos o processo em etapas menores, tratando primeiro as entidades e depois os relacionamentos. A definição das restrições de integridade foi uma das partes mais complexas, em razão das diferentes possibilidades e suas implicações. A revisão das formas normais foi mais direta, pois esses conceitos já haviam sido considerados durante o mapeamento.

Na implementação, dividimos as responsabilidades entre a geração da carga sintética e as consultas 1 a 4(por Rafael), as consultas 5, 7 e 9(por Flávia) e as consultas 6, 8 e 10(por Arthur). Mantivemos as decisões gerais do projeto em grupo. Na análise experimental, tivemos dificuldades práticas com as ferramentas, principalmente com o uso do MySQL Workbench durante a execução das consultas e a análise dos resultados. Percebemos também que não bastava identificar a versão de menor tempo médio: era necessário buscar compreender as diferenças nos planos de execução.

Como pontos de melhoria, poderíamos ter definido desde o início um padrão para a documentação das consultas, o registro das medições e a apresentação dos resultados. Isso teria facilitado a integração das contribuições individuais e a elaboração do relatório. Também seria interessante realizar novas campanhas com diferentes volumes de dados e condições de execução, permitindo uma comparação mais abrangente. Consideramos que a divisão das atividades contribuiu para a realização do trabalho, mas uma organização mais uniforme entre as etapas poderia ter tornado o processo mais eficiente.