import pyfiglet;
from modules.systemVerify import limpar_tela
import random
import string


def GerarSenha():
    limpar_tela();
    numcara = int(input("Deseja que a senha tenha quantos caracteres?\n\n"))
    limpar_tela()
    
    senha = "" # 2. CORRIGIDO: Agora a senha começa vazia de forma correta
    opcoes = string.ascii_letters + string.digits # 3. OTIMIZADO: Criado fora do loop
    
    for i in range(numcara):
        posicao = random.randint(0, len(opcoes) - 1)
        caractere = opcoes[posicao]
        senha += caractere
        
    print("Sua senha gerada é:", senha, "\n\n")
    input("> pressione qualquer tecla para retornar ao menu...")
    menu() # Faz voltar para o menu principal de forma limpa


def menu():
    limpar_tela();
    print(pyfiglet.figlet_format("Password\nGenerator"));
    print("(1)Iniciar\n(2)Sair")
    while True:
        res = input(">");
        if res=="1": GerarSenha();
        elif res=="2":
            limpar_tela();
            break;
        else: menu();
        return 0;
menu();