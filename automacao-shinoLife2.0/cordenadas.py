import subprocess
import time

while True:
    time.sleep(3)

    result = subprocess.run(["hyprctl", "cursorpos"], capture_output=True, text=True)
    x, y = result.stdout.strip().split(", ")

    print(f"Coordenadas capturadas: X = {x}, Y = {y}", flush=True)