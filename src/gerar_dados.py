import random
from datetime import datetime, timedelta, date

random.seed(42)


N_PESQUISADORES = 300
N_PROJETOS = 150
N_MODELOS = 60
N_DATASETS = 40
N_EXPERIMENTOS = 500000

# ---- Laboratórios do DCC  ----
LABS = [
    "CAMPS - Centro de Análise e Modelagem de Performance de Sistemas",
    "Pensi - Núcleo de Pesquisa em Engenharia Semiótica e Interação",
    "INSCRYPT - Laboratório de Segurança da Informação, Criptografia, Privacidade e Transparência",
    "J - Laboratório Multidisciplinar de Pesquisa em Jogos",
    "LabCS+X - Laboratório de Computação Interdisciplinar",
    "LabSoft - Laboratório de Engenharia de Software",
    "LaC - Laboratório de Compiladores",
    "LaPO - Laboratório de Pesquisa Operacional",
    "LabUai - Uncertainty in Artificial Intelligence Lab",
    "LATIN - Laboratório para Tratamento da Informação",
    "LBD.ai - Data & AI Research Lab",
    "LBS - Laboratório de Bioinformática e Sistemas",
    "LIA - Laboratório de Inteligência Artificial",
    "LECOM - Laboratório de Engenharia de Computadores",
    "LoCuS - Laboratório de Computação Social",
    "LUAR - Laboratório de Universalização de Acesso",
    "FutureLab",
    "SPEED - System Performance Evaluation and Experimental Development",
    "LLP - Laboratório de Linguagens de Programação",
    "NanoComp - Laboratório de Nanotecnologia Computacional e Nanocomputação",
    "T-REX - Theory Expertise Laboratory",
    "CCSC Research Lab - Laboratório de Ciência em Cibersegurança e Inteligência Artificial",
    "SENSE - Smart Sense",
    "VeRLab - Laboratório de Visão Computacional e Robótica",
    "Synergia - Laboratório de Engenharia de Software e Sistemas",
    "WiNet - Laboratório de Wireless Networks",
    "WISEMAP",
    "VoD - Laboratório de Vídeo Sob Demanda",
]
LOCALIZACAO = "ICEx, UFMG, Belo Horizonte"


AREAS = ["Inteligência Artificial", "Banco de Dados", "Redes", "Segurança",
         "Visão Computacional", "Engenharia de Software", "Jogos",
         "Otimização", "Bioinformática", "Sistemas"]
FUNCOES = ["Coordenador", "Pesquisador", "Bolsista", "Colaborador"]
TITULOS = ["IA na prevenção do Câncer", "IA na prevenção da gripe",
           "IA na prevenção da dengue", "IA no diagnóstico de diabetes",
           "Machine Learning otimizado", "Machine Learning rápido",
           "Redes neurais simples", "Classificação de imagens simples",
           "Visão computacional básica", "Reconhecimento de objetos",
           "Aprendizado de máquina na saúde", "IA para o trânsito"]
FINANCIADORES = ["Financiador A", "Financiador B", "Financiador C",
                 "Financiador D", "Financiador E"]
NOMES_MODELOS = ["Rede Neural", "Árvore de Decisão", "Floresta Aleatória",
                 "Regressão Logística", "Vizinho Mais Próximo", "Máquina de Vetores"]
VERSOES = ["1.0", "1.1", "2.0"]
FRAMEWORKS = ["Framework A", "Framework B", "Framework C",
              "Framework D", "Framework E"]
TEMAS_DATASET = ["Gatos", "Cachorros", "Flores", "Carros", "Frutas",
                 "Casas", "Aves", "Peixes", "Árvores", "Pessoas"]


out = open("dados.sql", "w", encoding="utf-8")
out.write("USE trabalhobd;\nSET autocommit=0;\n")

def inserir(tabela, colunas, linhas):
    # escreve INSERTs de 1000 em 1000 linhas
    for i in range(0, len(linhas), 1000):
        bloco = linhas[i:i + 1000]
        valores = ",\n".join("(" + ", ".join(repr(v) for v in l) + ")" for l in bloco)
        out.write(f"INSERT INTO {tabela} ({colunas}) VALUES\n{valores};\n")

# LABORATORIO
labs = [(i + 1, nome, LOCALIZACAO) for i, nome in enumerate(LABS)]
inserir("LABORATORIO", "id_laboratorio, nome_laboratorio, localizacao", labs)
n_labs = len(labs)

# MODELO
combos = [(n, v, f) for n in NOMES_MODELOS for v in VERSOES for f in FRAMEWORKS]
random.shuffle(combos)
modelos = [(i + 1,) + combos[i] for i in range(N_MODELOS)]
inserir("MODELO", "id_modelo, nome_modelo, versao, framework", modelos)

# DATASET
datasets = []
for i in range(N_DATASETS):
    nome = f"Imagens de {TEMAS_DATASET[i % len(TEMAS_DATASET)]} v{i // len(TEMAS_DATASET) + 1}"
    datasets.append((i + 1, nome, round(random.uniform(1, 5000), 2),
                     random.randint(1000, 1000000)))
inserir("DATASET", "id_dataset, nome_dataset, tamanho, quantidade_instancias", datasets)

# PESQUISADOR e AREA_PESQUISA
cpfs = [str(10000000000 + i) for i in range(N_PESQUISADORES)]
pesquisadores = []
areas = []
for i, cpf in enumerate(cpfs):
    pesquisadores.append((cpf, f"Pesquisador {i + 1}", f"pesquisador{i + 1}@exemplo.com",
                          f"Sala {random.randint(100, 399)}", random.randint(1, n_labs)))
    for a in random.sample(AREAS, random.randint(1, 3)):
        areas.append((cpf, a))
inserir("PESQUISADOR", "cpf, nome, email, sala, id_laboratorio", pesquisadores)
inserir("AREA_PESQUISA", "cpf_pesquisador, area_pesquisa", areas)

# PROJETO
projetos = []
for i in range(N_PROJETOS):
    data = date(2018, 1, 1) + timedelta(days=random.randint(0, 2900))
    projetos.append((i + 1, random.choice(TITULOS), f"Projeto de teste numero {i + 1}",
                     random.choice(FINANCIADORES), str(data), random.randint(1, n_labs)))
inserir("PROJETO", "id_projeto, titulo, descricao, financiador, data_inicio, id_laboratorio", projetos)

# PARTICIPA (3 a 8 pesquisadores por projeto, sem repetir)
participa = []
for p in range(1, N_PROJETOS + 1):
    for cpf in random.sample(cpfs, random.randint(3, 8)):
        participa.append((cpf, p, random.choice(FUNCOES)))
inserir("PARTICIPA", "cpf, id_projeto, funcao", participa)

# EXPERIMENTO
base = datetime(2024, 1, 1)
experimentos = []
for i in range(N_EXPERIMENTOS):
    inicio = base + timedelta(seconds=random.randint(0, 2 * 365 * 24 * 3600))
    fim = inicio + timedelta(minutes=random.randint(1, 600))
    experimentos.append((i + 1, str(inicio), str(fim), round(random.uniform(50, 99.99), 2),
                         random.randint(1, N_PROJETOS), random.randint(1, N_MODELOS),
                         random.randint(1, N_DATASETS)))
inserir("EXPERIMENTO", "id_experimento, hora_inicio, hora_fim, acuracia, id_projeto, id_modelo, id_dataset", experimentos)

out.write("COMMIT;\n")
out.close()
print("Arquivo dados.sql gerado.")