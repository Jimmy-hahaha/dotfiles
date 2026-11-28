#!/usr/bin/env python3
"""Waybar custom module: fixed MPRIS play/pause icon."""
import json
import subprocess
import time

ICONS = {"Playing": "󰏥", "Paused": "󰐌", "Stopped": ""}

while True:
    try:
        status = subprocess.check_output(
            ["playerctl", "-p", "playerctld", "status"],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=1,
        ).strip().splitlines()[0]
    except Exception:
        status = ""
    print(json.dumps({"text": ICONS.get(status, ""), "class": status.lower()}), flush=True)
    time.sleep(0.3)
