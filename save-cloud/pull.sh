#!/bin/bash

REPO_URL="https://github.com/BIXPART/Save-cyberpunk2077.git"
STEAM_APP_ID="2499350060"
GAME_NAME="Cyberpunk 2077"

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

get_steam_cmd() {
    if command -v steam &>/dev/null; then
        echo "steam"
    elif command -v flatpak &>/dev/null; then
        echo "flatpak"
    else
        echo ""
    fi
}

find_save_files() {
    local dir="$1"
    if [ -d "$dir/Saved Games" ]; then
        echo "$dir/Saved Games"
    elif [ -d "$dir/CD Projekt Red" ]; then
        echo "$dir/CD Projekt Red"
    else
        local count=$(ls -1 "$dir" 2>/dev/null | wc -l)
        if [ "$count" -eq 1 ] && [ -d "$dir/$(ls -1 "$dir")" ]; then
            echo "$dir/$(ls -1 "$dir")"
        else
            echo "$dir"
        fi
    fi
}

echo "=================================================="
echo "  SAVE-CLOUD - $GAME_NAME"
echo "=================================================="
echo ""
echo "  SO detectado: Linux"

SAVE_PATH=$(get_save_path)
echo "  Destino dos saves: $SAVE_PATH"
echo ""

TMPDIR=$(mktemp -d -t save-cloud-XXXXXX)
CLONE_DIR="$TMPDIR/Save-cyberpunk2077"

echo "[1/4] Clonando repositorio: $REPO_URL"
if ! git clone "$REPO_URL" "$CLONE_DIR" 2>/dev/null; then
    echo "[ERRO] Falha ao clonar repositorio."
    echo "       Verifique se o repositorio existe e se voce tem acesso."
    rm -rf "$TMPDIR"
    exit 1
fi
echo "      Repositorio clonado com sucesso."

SOURCE=$(find_save_files "$CLONE_DIR")
echo "       Saves encontrados em: $SOURCE"

if [ -d "$SAVE_PATH" ]; then
    echo ""
    read -p "Ja existem saves em '$SAVE_PATH'. Substituir? (s/N): " RESP
    if [[ ! "$RESP" =~ ^[sSs$Yy] ]]; then
        echo "Operacao cancelada."
        rm -rf "$TMPDIR"
        exit 0
    fi
else
    mkdir -p "$SAVE_PATH"
fi

echo "[2/4] Substituindo saves em:"
echo "       $SAVE_PATH"

if [ -d "$SAVE_PATH" ]; then
    BACKUP="$SAVE_PATH.backup"
    rm -rf "$BACKUP"
    cp -r "$SAVE_PATH" "$BACKUP"
    echo "      Backup salvo em: $BACKUP"
fi

rm -rf "$SAVE_PATH"/*
cp -r "$SOURCE/"* "$SAVE_PATH/" 2>/dev/null
echo "      Saves substituidos com sucesso."
echo ""

echo "[3/4] Iniciando $GAME_NAME via Steam..."
STEAM_CMD=$(get_steam_cmd)

if [ -z "$STEAM_CMD" ]; then
    echo "[ERRO] Steam nao encontrado."
    rm -rf "$TMPDIR"
    exit 1
fi

if [ "$STEAM_CMD" = "flatpak" ]; then
    flatpak run com.valvesoftware.Steam -applaunch "$STEAM_APP_ID" &
else
    steam -applaunch "$STEAM_APP_ID" &
fi

echo "[4/4] Jogo iniciado! Boa jogatina, V!"
echo ""
echo "=================================================="
echo "  Operacao concluida!"
echo "=================================================="

rm -rf "$TMPDIR"
