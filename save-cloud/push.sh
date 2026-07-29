#!/bin/bash

REPO_URL="https://github.com/BIXPART/Save-cyberpunk2077.git"
STEAM_APP_ID="2499350060"
GAME_NAME="Cyberpunk 2077"
REPO_DIR="$(dirname "$(readlink -f "$0")")/Save-cyberpunk2077"

get_save_path() {
    local candidates=(
        "$HOME/.local/share/Steam/steamapps/compatdata"
        "$HOME/.steam/steam/steamapps/compatdata"
        "$HOME/.var/app/com.valvesoftware.Steam/.steam/steam/steamapps/compatdata"
    )
    for base in "${candidates[@]}"; do
        local prefix="$base/$STEAM_APP_ID/pfx/drive_c/users/steamuser/Saved Games/CD Projekt Red/$GAME_NAME"
        if [ -d "$prefix" ]; then
            echo "$prefix"
            return
        fi
    done
    echo "${candidates[0]}/$STEAM_APP_ID/pfx/drive_c/users/steamuser/Saved Games/CD Projekt Red/$GAME_NAME"
}

echo "=================================================="
echo "  SAVE-PUSH - $GAME_NAME"
echo "=================================================="
echo ""
echo "  SO detectado: Linux"

SAVE_PATH=$(get_save_path)
echo "  Pasta de saves: $SAVE_PATH"

if [ ! -d "$SAVE_PATH" ]; then
    echo ""
    echo "[ERRO] Pasta de saves nao encontrada:"
    echo "       $SAVE_PATH"
    echo "       Verifique se o jogo ja foi aberto pelo menos uma vez."
    exit 1
fi

echo ""

if [ -d "$REPO_DIR" ]; then
    echo "[1/5] Repositorio ja existe. Atualizando..."
    if ! git -C "$REPO_DIR" pull 2>/dev/null; then
        echo "      Pull falhou. Tentando push para sincronizar..."
        git -C "$REPO_DIR" push -u origin main
    fi
else
    echo "[1/5] Clonando repositorio: $REPO_URL"
    git clone "$REPO_URL" "$REPO_DIR"
fi
echo "      Repositorio pronto."
echo ""

echo "[2/5] Copiando saves atuais para o repositorio..."
DEST="$REPO_DIR/Saved Games/CD Projekt Red/$GAME_NAME"
rm -rf "$DEST"
mkdir -p "$(dirname "$DEST")"
cp -r "$SAVE_PATH" "$DEST"
echo "      Saves copiados de:"
echo "       $SAVE_PATH"
echo "      Para:"
echo "       $DEST"
echo ""

echo "[3/5] Verificando alteracoes..."
git -C "$REPO_DIR" add .
CHANGES=$(git -C "$REPO_DIR" status --porcelain)

if [ -z "$CHANGES" ]; then
    echo "      Nenhuma alteracao detectada. Nada para enviar."
    echo ""
    echo "=================================================="
    echo "  Saves ja estavam atualizados."
    echo "=================================================="
    exit 0
fi

TIMESTAMP=$(date +"%d/%m/%Y %H:%M")
MESSAGE="Save atualizado - $TIMESTAMP"

echo "[4/5] Fazendo commit: \"$MESSAGE\""
git -C "$REPO_DIR" commit -m "$MESSAGE"

echo "[5/5] Fazendo push..."
if git -C "$REPO_DIR" push; then
    echo "      Push concluido!"
else
    echo "[ERRO] Falha no push."
    exit 1
fi

echo ""
echo "=================================================="
echo "  Saves enviados com sucesso!"
echo "=================================================="
