//Máximo 12 paginas
# TP2 de Introdução a Banco de Dados
## BD para Benchmark de experimentos em Machine Learning e IA

### Grupo 15 - Integrantes:
- Arthur Araújo Emídio, 2025050970
- Flávia Oliveira,
- Rafael Nacif,

## 1. Resumo (Abstract)

Este trabalho apresenta um banco de dados relacional para registrar e consultar experimentos de aprendizado de máquina realizados em projetos de pesquisa, com foco na classificação de imagens. Cada experimento corresponde a uma execução individual de um modelo sobre um conjunto de dados. O registro associa essa execução ao projeto responsável e guarda a acurácia obtida e os horários de início e término, dos quais se pode calcular o tempo de processamento. A base também organiza os pesquisadores, suas áreas de pesquisa e laboratórios, além das funções que desempenham nos projetos. Assim, os experimentos podem ser relacionados aos modelos, conjuntos de dados, projetos e equipes envolvidos. O sistema trata do armazenamento e da consulta dessas informações, sem executar o treinamento dos modelos. O modelo entidade-relacionamento foi mapeado para um esquema relacional de oito relações.

## 2. Objetivo

O objetivo da aplicação é reunir informações que permitam consultar e comparar experimentos registrados em diferentes projetos de pesquisa. Com esses dados, pretende-se identificar os modelos e conjuntos de dados utilizados em cada execução, calcular a acurácia média dos modelos, avaliar o tempo médio de processamento e localizar projetos com maior número de experimentos. Essas consultas atendem às necessidades de análise previstas para o domínio. No trabalho, também serão usadas para comparar diferentes formulações SQL equivalentes. Essa comparação considera os tempos de execução no MySQL, conforme previsto no TP2. A carga de dados, as consultas efetivamente implementadas e os resultados de desempenho serão descritos nas seções posteriores.

## 3.Modelagem do Programa:

### Análise do mini-mundo e levantamento de requisitos

O mini-mundo considerado reúne a atividade de pesquisa em aprendizado de máquina. Pesquisadores vinculam-se a laboratórios e podem participar de projetos; os projetos reúnem experimentos, e cada experimento registra os horários de início e término, a acurácia obtida, o modelo e o conjunto de dados utilizados. Um modelo ou conjunto de dados pode aparecer em vários experimentos. O sistema se limita ao registro e à consulta dessas informações e não executa o treinamento dos modelos.

### Modelo entidade-relacionamento

O modelo conceitual representa seis entidades: LABORATÓRIO, PESQUISADOR, PROJETO, MODELO, DATASET e EXPERIMENTO. PESQUISADOR relaciona-se a LABORATÓRIO, e PROJETO também se relaciona a LABORATÓRIO. Um PROJETO pode conter vários EXPERIMENTOS, enquanto cada EXPERIMENTO pertence a um único PROJETO. Cada EXPERIMENTO utiliza um MODELO e um DATASET, que podem ser reutilizados em outras execuções. PESQUISADOR e PROJETO relacionam-se por PARTICIPA, um relacionamento M:N que possui o atributo função.

O atributo área de pesquisa de PESQUISADOR é multivalorado. O tempo de processamento de EXPERIMENTO é derivado dos horários de início e término. Esses elementos estão representados no diagrama ER e orientam o mapeamento relacional apresentado na seção seguinte. O diagrama está previsto para inclusão nesta seção.

## 4. Projeto Lógico

### Mapeamento para o esquema relacional

Cada entidade do modelo ER dá origem a uma relação. As áreas de pesquisa de cada pesquisador formam a relação `AREA_PESQUISA`. O relacionamento M:N entre pesquisadores e projetos dá origem a `PARTICIPA`, que registra a função de cada pesquisador no projeto. O sublinhado identifica os atributos que compõem a chave primária.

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

Em `AREA_PESQUISA`, cada linha associa um pesquisador a uma única área, preservando a atomicidade dos valores (1FN). Em `PARTICIPA`, a função depende do par formado pelo pesquisador e pelo projeto (2FN). A análise do grupo também identificou a ausência de dependências transitivas entre atributos não-chave, concluindo que o esquema atende à 3FN. A duração de cada experimento é calculada pela diferença entre os horários de término e início.

### Restrições de integridade

Cada seta parte da chave estrangeira e aponta para a chave referenciada. A letra sobre a seta indica o efeito da exclusão do registro referenciado. O bloqueio ($b$, `RESTRICT`) impede a exclusão enquanto houver registros dependentes. A propagação ($p$, `CASCADE`) exclui também esses registros.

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

Por exemplo, a presença de um pesquisador em `PARTICIPA` impede a exclusão do projeto. Uma vez removidas todas as participações, excluir o projeto remove também seus experimentos.

O esquema exige unicidade para o nome do laboratório, o e-mail do pesquisador e a combinação de nome, versão e framework do modelo. O tamanho do dataset e a quantidade de instâncias devem ser positivos. A acurácia varia de 0 a 100, e o horário de término deve ser igual ou posterior ao de início.

## Fontes consideradas
- no repostitório github do grupo:
[Link]

## 5.Projeto Físico e Implementação:
// Esquema Relacional -> Esquema físico
// Definição da Carga de Dados
// Consultas

## 6.Analise Experimental
// Testes, e análise de Casos específicos

## 7.Conclusão

## Autocrítica:
// Como diverge do restante do relatório
// Utilizar o outro arquivo para definir


### Grupo:

### Pessoais:



