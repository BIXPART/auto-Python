import os
import sys
import shutil
import subprocess
import platform
import datetime

REPO_URL = "https://github.com/BIXPART/Save-cyberpunk2077.git"
STEAM_APP_ID = "2499350060"
GAME_NAME = "Cyberpunk 2077"
REPO_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "Save-cyberpunk2077")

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

def clone_or_update_repo():
    if os.path.isdir(REPO_DIR):
        print("[1/5] Repositorio ja existe. Atualizando...")
        result = subprocess.run(["git", "-C", REPO_DIR, "pull"], capture_output=True, text=True)
        if result.returncode != 0:
            print("      Pull falhou. Tentando push para sincronizar...")
            subprocess.run(["git", "-C", REPO_DIR, "push", "-u", "origin", "main"], check=True)
    else:
        print(f"[1/5] Clonando repositorio: {REPO_URL}")
        subprocess.run(["git", "clone", REPO_URL, REPO_DIR], check=True)
    print("      Repositorio pronto.")

def copy_saves_to_repo(save_path):
    print("[2/5] Copiando saves atuais para o repositorio...")
    dest = os.path.join(REPO_DIR, "Saved Games", "CD Projekt Red", GAME_NAME)
    if os.path.isdir(dest):
        shutil.rmtree(dest)
    shutil.copytree(save_path, dest)
    print(f"      Saves copiados de:\n       {save_path}")
    print(f"      Para:\n       {dest}")

def has_changes():
    result = subprocess.run(
        ["git", "-C", REPO_DIR, "status", "--porcelain"],
        capture_output=True, text=True
    )
    return bool(result.stdout.strip())

def commit_and_push():
    print("[3/5] Verificando alteracoes...")
    if not has_changes():
        print("      Nenhuma alteracao detectada. Nada para enviar.")
        return False

    timestamp = datetime.datetime.now().strftime("%d/%m/%Y %H:%M")
    message = f"Save atualizado - {timestamp}"

    print(f"[4/5] Fazendo commit: \"{message}\"")
    subprocess.run(["git", "-C", REPO_DIR, "add", "."], check=True)
    subprocess.run(["git", "-C", REPO_DIR, "commit", "-m", message], check=True)

    print("[5/5] Fazendo push...")
    subprocess.run(["git", "-C", REPO_DIR, "push"], check=True)
    print("      Push concluido!")
    return True

def main():
    print("=" * 50)
    print(f"  SAVE-PUSH - {GAME_NAME}")
    print("=" * 50)
    print()

    system = platform.system()
    print(f"  SO detectado: {system}")

    save_path = get_save_path()
    print(f"  Pasta de saves: {save_path}")

    if not os.path.isdir(save_path):
        print(f"\n[ERRO] Pasta de saves nao encontrada:\n       {save_path}")
        print("       Verifique se o jogo ja foi aberto pelo menos uma vez.")
        sys.exit(1)

    print()
    clone_or_update_repo()
    print()
    copy_saves_to_repo(save_path)
    print()
    success = commit_and_push()
    print()
    print("=" * 50)
    if success:
        print("  Saves enviados com sucesso!")
    else:
        print("  Saves ja estavam atualizados.")
    print("=" * 50)

if __name__ == "__main__":
    main()
