import subprocess
import time
import os
import atexit

_ydotoold = None

def _start_daemon():
    global _ydotoold
    if _ydotoold is not None:
        return
    bin_dir = os.path.dirname(os.path.abspath(__file__))
    daemon = os.path.join(bin_dir, "ydotoold")
    if not os.path.exists(daemon):
        daemon = "ydotoold"
    _ydotoold = subprocess.Popen(
        [daemon], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
    )
    time.sleep(0.5)
    atexit.register(_stop_daemon)

def _stop_daemon():
    global _ydotoold
    if _ydotoold:
        _ydotoold.terminate()
        _ydotoold = None

def _ydotool(args):
    _start_daemon()
    bin_dir = os.path.dirname(os.path.abspath(__file__))
    tool = os.path.join(bin_dir, "ydotool")
    if not os.path.exists(tool):
        tool = "ydotool"
    subprocess.run([tool] + args)

def moveTo(x, y, duration=0):
    _ydotool(["mousemove", "--absolute", str(x), str(y)])

def click():
    _ydotool(["click", "0x1"])

def moveRel(dx, dy, duration=0):
    _ydotool(["mousemove", str(dx), str(dy)])
