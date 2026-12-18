#!/usr/bin/env python3
"""StableBar stream provider for tagwm: one JSON line each time tagwm's state changes.

tagwm writes ~/Library/Application Support/tagwm/state on every change (tags, layout, focus).
A kqueue on its folder wakes this script on each write, so it never polls.
TITLE in the state file is untrusted text: it only goes into JSON strings, never into a command.
"""
import json
import os
import select
import sys

DIR = os.path.expanduser("~/Library/Application Support/tagwm")
STATE = os.path.join(DIR, "state")
TAGWM = os.path.expanduser("~/.local/bin/tagwm")


def read_state():
    try:
        with open(STATE, encoding="utf-8") as f:
            return dict(line.rstrip("\n").split("=", 1) for line in f if "=" in line)
    except OSError:
        return {}


def number(value):
    digits = "".join(c for c in value if c.isdigit())
    return int(digits) if digits else 0


def output(state):
    view, occupied = number(state.get("VIEW", "")), number(state.get("OCCUPIED", ""))
    tags = []
    for n in range(1, 10):
        bit = 1 << (n - 1)
        if not (view | occupied) & bit:
            continue  # an empty tag that is not in view takes no space
        tags.append({
            # one of the two fields, so the config can style the current tag with the theme's tokens
            ("current" if view & bit else "other"): str(n),
            # left click views the tag, right click adds it to the view (as in the SketchyBar config)
            "cmd": f'[ "$BUTTON" = right ] && "{TAGWM}" toggleview {n} || "{TAGWM}" view {n}',
        })
    app, title = state.get("APP", ""), state.get("TITLE", "")
    label = app if not title or title == app else f"{app} | {title}"
    return {
        "text": label,
        "fields": {"layout": state.get("LAYOUT", ""), "app": label},
        "lists": {"tags": tags},
    }


def main():
    kq = select.kqueue()
    fd = os.open(DIR, os.O_RDONLY)
    # tagwm replaces the file (atomic write), which is a write to the folder
    watch = select.kevent(fd, filter=select.KQ_FILTER_VNODE,
                          flags=select.KQ_EV_ADD | select.KQ_EV_CLEAR, fflags=select.KQ_NOTE_WRITE)
    kq.control([watch], 0)
    last = None
    while True:
        line = json.dumps(output(read_state()), ensure_ascii=False)
        if line != last:
            print(line, flush=True)
            last = line
        kq.control(None, 1)


if __name__ == "__main__":
    try:
        main()
    except (BrokenPipeError, KeyboardInterrupt):
        sys.exit(0)
