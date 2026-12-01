//O vídeo é no máximo 20 minutos, então eu peço que cada um já comece a preparar isso
//Já que pode demandar edição, ou não ficar bom de primeira

// Tentem escrever um pouco da própria autocritica enquanto faz as tarefas
// Depois a gente pega o que tem pronto, e monta um texto bom, é mais fácil do que pegar tudo do 0;

# Peço que cada um escolha a partir de agora quais consultas quer Implementar, para dividirmos o trabalho. Põe o nome embaixo da que você quer fazer, e descreve a ideia(para não ter duplicidade)

Como cada integrante deve entregar sua parte
Para evitar inconsistências, eu estabeleceria um pequeno padrão.

Cada consulta deve possuir:
1. Especificação textual: o que queremos descobrir.
2. Versão SQL A: primeira implementação.
3. Versão SQL B: implementação alternativa equivalente.
4. Justificativa: o que mudou entre as versões.
5. Resultados: tempo médio das cinco execuções de cada versão.
6. Análise: qual foi mais rápida e uma possível explicação.

// Integrante: Rafael
// maior volume, porém menos Complexo
# 1 Apenas Seleção e Projeção;

Lista o identificador, o horário de início e a acurácia dos experimentos que atingiram pelo menos 95% de acurácia.

# 2 Apenas Seleção e Projeção;

Lista o identificador, o horário de início e a acurácia dos experimentos iniciados entre 1º de janeiro e 31 de março de 2025, inclusive.

# 3 Junção de Duas Relações;

Lista os experimentos que usaram modelos do Framework A e atingiram pelo menos 90% de acurácia. Mostra o identificador e a acurácia de cada experimento, além do nome e da versão do modelo.

# 4 Junção de Duas Relações;

Lista os experimentos que atingiram pelo menos 99% de acurácia em datasets com mais de 900.000 instâncias. Mostra os identificadores do experimento e do dataset, além da acurácia obtida.

//Da para deixar mais interessante também se quiserem

//Integrantes Flavia(ímpares) e Arthur(pares)
//Da para dividir ao meio
//separar impar/par para evitar trabalho repetitivo
# 5 Junção de Duas Relações;

Lista o CPF e o nome de cada pesquisador que coordena pelo menos um projeto. Cada pesquisador aparece uma única vez.

# 6 Junção de Três/ou mais relações, e duas comparações

Lista os experimentos que usaram modelos do Framework A em datasets com mais de 800.000 instâncias. Mostra o identificador e a acurácia de cada experimento, além dos nomes do modelo e do dataset.

# 7 Junção de Três/ou mais relações, e duas comparações

Lista os experimentos que usaram modelos do Framework A e atingiram pelo menos 90% de acurácia. Como na consulta 3, mostra o identificador do experimento, a acurácia, o nome e a versão do modelo. Aqui, o resultado inclui também o nome do dataset.

# 8 Junção de Três/ou mais relações, e duas comparações

Lista o CPF e o nome de cada pesquisador que participa de um projeto com pelo menos um experimento de acurácia superior a 95% no dataset de ID 10. Cada pesquisador aparece uma única vez.

# 9 Função de Agregação sobre a junção de pelo menos duas relações

Para cada modelo usado no dataset de ID 1, conta os experimentos nesse dataset e calcula a acurácia média e a máxima. O resultado identifica o modelo por ID, nome, versão e framework.

# 10 Função de Agregação sobre a junção de pelo menos duas relações

Para cada dataset usado em pelo menos um experimento, conta os experimentos e calcula sua duração média em segundos. O resultado inclui o ID, o nome e a quantidade de instâncias do dataset.

//Lembrar que é obrigatório formular cada consulta de pelo menos duas formas diferente
//E comparar as diferenças nos testes
