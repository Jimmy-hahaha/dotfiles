#!/usr/bin/env python3
"""Waybar custom module: scrolling MPRIS title (via playerctld)."""
import json
import os
import subprocess
import time
import unicodedata

WIDTH = 16
DELAY = 0.12
REFRESH_EVERY = 12
STATE = os.path.expanduser("~/.cache/waybar-mpris-scroll.json")
PLAYER = "playerctld"
ICONS = {"Playing": "󰏥", "Paused": "󰐌", "Stopped": ""}


def ctrl(*args):
    try:
        out = subprocess.check_output(
            ["playerctl", "-p", PLAYER, *args],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=1,
        ).strip()
        return out.splitlines()[0] if out else ""
    except Exception:
        return ""


def cols(s):
    return sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in s)


def slice_cols(s, start, width):
    pos = 0
    begin = 0
    for i, ch in enumerate(s):
        w = 2 if unicodedata.east_asian_width(ch) in "WF" else 1
        if pos >= start:
            begin = i
            break
        pos += w
    else:
        begin = len(s)

    out = []
    used = 0
    for ch in s[begin:]:
        w = 2 if unicodedata.east_asian_width(ch) in "WF" else 1
        if used + w > width:
            break
        out.append(ch)
        used += w
    return "".join(out)


def slice_from(s, start, width):
    out = []
    used = 0
    n = len(s)
    for k in range(n):
        ch = s[(start + k) % n]
        w = 2 if unicodedata.east_asian_width(ch) in "WF" else 1
        if used + w > width:
            break
        out.append(ch)
        used += w
    return "".join(out)


def pad_cols(s, width):
    return s + "\u00a0" * max(0, width - cols(s))


def load_state(title):
    try:
        with open(STATE) as f:
            st = json.load(f)
        if st.get("title") == title:
            return st
    except Exception:
        pass
    return {"title": title, "offset": 0}


def save_state(st):
    try:
        os.makedirs(os.path.dirname(STATE), exist_ok=True)
        with open(STATE, "w") as f:
            json.dump(st, f)
    except Exception:
        pass


def main():
    status = ""
    title = ""
    artist = ""
    st = {"title": "", "offset": 0}
    tick = 0

    while True:
        if tick % REFRESH_EVERY == 0:
            status = ctrl("status")
            new_title = ctrl("metadata", "--format", "{{title}}")
            artist = ctrl("metadata", "--format", "{{artist}}")
            if new_title != title:
                title = new_title
                st = load_state(title)

        if not title and not artist:
            print(json.dumps({"text": "", "class": ""}), flush=True)
            time.sleep(DELAY)
            tick += 1
            continue

        base = title or artist
        scrolled = base
        if cols(base) > WIDTH:
            loop = base + "\u00a0" * 3
            start = st["offset"] % len(loop)
            scrolled = slice_from(loop, start, WIDTH)
            if status == "Playing":
                st["offset"] += 1
                save_state(st)

        text = pad_cols(scrolled, WIDTH)
        print(json.dumps({"text": text, "class": status.lower()}), flush=True)
        time.sleep(DELAY)
        tick += 1


if __name__ == "__main__":
    main()
