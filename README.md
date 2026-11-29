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

//Integrante 1 
// maior volume, porém mais simples
# 1 Apenas Seleção e Projeção;
# 2 Apenas Seleção e Projeção;
# 3 Junção de Duas Relações;
# 4 Junção de Duas Relações;
//Da para deixar mais interessante também se quiserem

//Integrante 2 e 3
//Da para dividir ao meio
//Ou separar impar/par para evitar trabalho repetitivo
# 5 Junção de Duas Relações;
# 6 Junção de Três/ou mais relações, e duas comparações
# 7 Junção de Três/ou mais relações, e duas comparações
# 8 Junção de Três/ou mais relações, e duas comparações
# 9 Função de Agregação sobre a junção de pelo menos duas elações
# 10 Função de Agregação sobre a junção de pelo menos duas elações

//Lembrar que é obrigatório formular cada consulta de pelo menos duas formas diferente
//E comparar as diferenças nos testes