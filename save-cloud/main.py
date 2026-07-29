import os
import sys
import shutil
import subprocess
import platform
import tempfile
import time
import json

REPO_URL = "https://github.com/BIXPART/Save-cyberpunk2077.git"
STEAM_APP_ID = "2499350060"
GAME_NAME = "Cyberpunk 2077"

def get_save_path():
    system = platform.system()
    if system == "Windows":
        return os.path.join(
            os.environ["USERPROFILE"],
            "Saved Games", "CD Projekt Red", GAME_NAME
        )
    elif system == "Linux":
        candidates = [
            os.path.expanduser("~/.local/share/Steam/steamapps/compatdata"),
            os.path.expanduser("~/.steam/steam/steamapps/compatdata"),
            os.path.expanduser("~/.var/app/com.valvesoftware.Steam/.steam/steam/steamapps/compatdata"),
        ]
        for base in candidates:
            prefix = os.path.join(base, STEAM_APP_ID, "pfx", "drive_c", "users", "steamuser", "Saved Games", "CD Projekt Red", GAME_NAME)
            if os.path.isdir(prefix):
                return prefix
        return os.path.join(candidates[0], STEAM_APP_ID, "pfx", "drive_c", "users", "steamuser", "Saved Games", "CD Projekt Red", GAME_NAME)
    else:
        print(f"[ERRO] SO nao suportado: {system}")
        sys.exit(1)

def get_steam_launch_command():
    system = platform.system()
    if system == "Windows":
        steam_paths = [
            r"C:\Program Files (x86)\Steam\steam.exe",
            r"C:\Program Files\Steam\steam.exe",
            os.path.join(os.environ.get("PROGRAMFILES(X86)", ""), "Steam", "steam.exe"),
        ]
        for p in steam_paths:
            if os.path.isfile(p):
                return [p, "-applaunch", STEAM_APP_ID]
        return ["steam", "-applaunch", STEAM_APP_ID]
    elif system == "Linux":
        candidates = [
            shutil.which("steam"),
            shutil.which("flatpak"),
        ]
        if candidates[0]:
            return [candidates[0], "-applaunch", STEAM_APP_ID]
        if candidates[1]:
            return [candidates[1], "run", "com.valvesoftware.Steam", "-applaunch", STEAM_APP_ID]
        return ["steam", "-applaunch", STEAM_APP_ID]
    return None

def clone_repo(dest):
    print(f"[1/4] Clonando repositorio: {REPO_URL}")
    if os.path.isdir(dest):
        shutil.rmtree(dest)
    subprocess.run(["git", "clone", REPO_URL, dest], check=True)
    print("      Repositorio clonado com sucesso.")

def find_save_files(clone_dir):
    saved_games = os.path.join(clone_dir, "Saved Games")
    if os.path.isdir(saved_games):
        return saved_games
    cdpr = os.path.join(clone_dir, "CD Projekt Red")
    if os.path.isdir(cdpr):
        return cdpr
    contents = os.listdir(clone_dir)
    if len(contents) == 1 and os.path.isdir(os.path.join(clone_dir, contents[0])):
        return os.path.join(clone_dir, contents[0])
    return clone_dir

def backup_saves(save_path):
    if not os.path.isdir(save_path):
        return None
    backup_path = save_path + ".backup"
    if os.path.isdir(backup_path):
        shutil.rmtree(backup_path)
    shutil.copytree(save_path, backup_path)
    print(f"      Backup salvo em: {backup_path}")
    return backup_path

def replace_saves(source, dest):
    print(f"[2/4] Substituindo saves em:\n       {dest}")
    os.makedirs(dest, exist_ok=True)
    backup_saves(dest)
    for item in os.listdir(source):
        s = os.path.join(source, item)
        d = os.path.join(dest, item)
        if os.path.isdir(s):
            if os.path.isdir(d):
                shutil.rmtree(d)
            shutil.copytree(s, d)
        else:
            shutil.copy2(s, d)
    print("      Saves substituidos com sucesso.")

def launch_game():
    cmd = get_steam_launch_command()
    if cmd is None:
        print("[ERRO] Nao foi possivel encontrar o Steam.")
        return False
    print(f"[3/4] Iniciando {GAME_NAME} via Steam...")
    print(f"       Comando: {' '.join(cmd)}")
    try:
        subprocess.Popen(cmd)
        print("[4/4] Jogo iniciado! Boa jogatina, V!")
        return True
    except FileNotFoundError:
        print(f"[ERRO] Comando nao encontrado: {cmd[0]}")
        print("       Verifique se o Steam esta instalado.")
        return False

def main():
    print("=" * 50)
    print(f"  SAVE-CLOUD - {GAME_NAME}")
    print("=" * 50)
    print()

    system = platform.system()
    print(f"  SO detectado: {system}")
    save_path = get_save_path()
    print(f"  Destino dos saves: {save_path}")
    print()

    with tempfile.TemporaryDirectory(prefix="save-cloud-") as tmpdir:
        clone_dir = os.path.join(tmpdir, "Save-cyberpunk2077")
        try:
            clone_repo(clone_dir)
        except subprocess.CalledProcessError as e:
            print(f"[ERRO] Falha ao clonar repositorio: {e}")
            print("       Verifique se o repositorio existe e se voce tem acesso.")
            sys.exit(1)
        except FileNotFoundError:
            print("[ERRO] Git nao encontrado. Instale o git primeiro.")
            sys.exit(1)

        source = find_save_files(clone_dir)
        print(f"       Saves encontrados em: {source}")

        if os.path.isdir(save_path):
            print()
            resp = input(f"Ja existem saves em '{save_path}'. Substituir? (s/N): ").strip().lower()
            if resp not in ("s", "sim", "y", "yes"):
                print("Operacao cancelada.")
                sys.exit(0)
        else:
            os.makedirs(save_path, exist_ok=True)

        replace_saves(source, save_path)
        print()
        launch_game()

    print()
    print("=" * 50)
    print("  Operacao concluida!")
    print("=" * 50)

if __name__ == "__main__":
    main()
