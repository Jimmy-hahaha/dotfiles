#!/usr/bin/env python3
"""True pixel-smooth MPRIS marquee as a Wayland layer-shell overlay."""
import fcntl
import os
import subprocess
import time

import cairo
import gi

gi.require_version("Gdk", "3.0")
gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
gi.require_version("PangoCairo", "1.0")
from gi.repository import GLib, Gdk, Gtk, GtkLayerShell, Pango, PangoCairo

WIDTH = 200
HEIGHT = 28
PAD = 8
ICON_W = 22
TITLE_X = PAD + ICON_W
TITLE_W = WIDTH - TITLE_X - PAD
SPEED = 0.6  # px per frame at ~30 fps
REFRESH_MS = 100
METADATA_EVERY = 10

ICONS = {"Playing": "󰏥", "Paused": "󰐌", "Stopped": ""}
COLORS = {
    "playing": (0.486, 0.616, 0.588, 1.0),
    "paused": (0.604, 0.604, 0.604, 1.0),
}

LOCK_PATH = os.path.expanduser("~/.cache/mpris-marquee.lock")
os.makedirs(os.path.dirname(LOCK_PATH), exist_ok=True)
lock_fp = open(LOCK_PATH, "w")
try:
    fcntl.flock(lock_fp, fcntl.LOCK_EX | fcntl.LOCK_NB)
except BlockingIOError:
    raise SystemExit(0)

status = ""
title = ""
artist = ""
offset = 0.0
frame = 0


def ctrl(*args):
    try:
        out = subprocess.check_output(
            ["playerctl", "-p", "playerctld", *args],
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=1,
        ).strip()
        return out.splitlines()[0] if out else ""
    except Exception:
        return ""


def refresh():
    global status, title, artist, offset
    new_status = ctrl("status")
    new_title = ctrl("metadata", "--format", "{{title}}")
    new_artist = ctrl("metadata", "--format", "{{artist}}")
    if new_title != title:
        offset = 0.0
    status, title, artist = new_status, new_title, new_artist


def layout(widget, text, size=13):
    font = Pango.FontDescription("JetBrainsMono Nerd Font Mono")
    font.set_absolute_size(size * Pango.SCALE)
    lay = Pango.Layout(widget.get_pango_context())
    lay.set_font_description(font)
    lay.set_text(text or "")
    return lay


def draw(win, cr):
    color = COLORS.get(status.lower(), COLORS["paused"])
    if not title and not artist:
        cr.set_operator(cairo.OPERATOR_CLEAR)
        cr.paint()
        return

    cr.set_operator(cairo.OPERATOR_CLEAR)
    cr.paint()
    cr.set_operator(cairo.OPERATOR_OVER)

    icon = ICONS.get(status, "")
    if icon:
        ilay = layout(win, icon)
        iw, ih = ilay.get_pixel_size()
        cr.move_to(PAD, (HEIGHT - ih) / 2)
        cr.set_source_rgba(*color)
        PangoCairo.show_layout(cr, ilay)

    text = title or artist
    tlay = layout(win, text)
    tw, th = tlay.get_pixel_size()
    y = (HEIGHT - th) / 2

    cr.save()
    cr.rectangle(TITLE_X, 0, TITLE_W, HEIGHT)
    cr.clip()
    cr.set_source_rgba(*color)

    if tw <= TITLE_W:
        cr.move_to(TITLE_X, y)
        PangoCairo.show_layout(cr, tlay)
    else:
        gap = 3 * 13
        loop_w = tw + gap
        pos = TITLE_X - (offset % loop_w)
        cr.move_to(pos, y)
        PangoCairo.show_layout(cr, tlay)
        cr.move_to(pos + loop_w, y)
        PangoCairo.show_layout(cr, tlay)
    cr.restore()


def tick():
    global frame, offset
    frame += 1
    if frame % METADATA_EVERY == 0:
        refresh()
    if title and status == "Playing":
        offset += SPEED
    window.queue_draw()
    return True


def run(cmd):
    try:
        subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        pass


def on_button(widget, event):
    if event.button == 1:
        run(["playerctl", "-p", "playerctld", "play-pause"])
    elif event.button == 2:
        run(["playerctl", "-p", "playerctld", "previous"])
    elif event.button == 3:
        run(["playerctl", "-p", "playerctld", "next"])
    return True


def on_scroll(widget, event):
    if event.direction == Gdk.ScrollDirection.UP:
        run(["playerctl", "-p", "playerctld", "next"])
    elif event.direction == Gdk.ScrollDirection.DOWN:
        run(["playerctl", "-p", "playerctld", "previous"])
    return True


refresh()
window = Gtk.Window(type=Gtk.WindowType.TOPLEVEL)
window.set_decorated(False)
window.set_app_paintable(True)
window.set_size_request(WIDTH, HEIGHT)
window.set_default_size(WIDTH, HEIGHT)
visual = window.get_screen().get_rgba_visual()
if visual:
    window.set_visual(visual)

GtkLayerShell.init_for_window(window)
GtkLayerShell.set_namespace(window, "mpris-marquee")
GtkLayerShell.set_layer(window, GtkLayerShell.Layer.TOP)
GtkLayerShell.set_anchor(window, GtkLayerShell.Edge.LEFT, True)
GtkLayerShell.set_anchor(window, GtkLayerShell.Edge.TOP, True)
GtkLayerShell.set_margin(window, GtkLayerShell.Edge.LEFT, 0)
GtkLayerShell.set_margin(window, GtkLayerShell.Edge.TOP, 0)
GtkLayerShell.set_exclusive_zone(window, 0)

area = Gtk.DrawingArea()
area.set_events(Gdk.EventMask.BUTTON_PRESS_MASK | Gdk.EventMask.SCROLL_MASK)
area.connect("draw", draw)
area.connect("button-press-event", on_button)
area.connect("scroll-event", on_scroll)
window.add(area)
window.show_all()
GLib.timeout_add(REFRESH_MS, tick)
Gtk.main()
