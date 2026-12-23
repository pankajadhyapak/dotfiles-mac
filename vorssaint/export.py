#!/usr/bin/env python3
# Export Vorssaint's live settings into its backup format, the same as Settings > Export settings.
# The backup lists every setting (defaults filled in); the defaults domain has only the set ones plus app state.
# So: keep the backup's keys, take each live value from the defaults domain, keep the rest.
# Writes vorssaint/settings.plist and ~/.config/vorssaint/settings.plist (Vorssaint applies that one at launch).
# shortcut: a setting added in a new Vorssaint version is missed until one Export settings from the UI.
import os, plistlib, subprocess

home = os.path.expanduser("~")
backup = os.path.join(home, ".dotfiles/vorssaint/settings.plist")
targets = [backup, os.path.join(home, ".config/vorssaint/settings.plist")]

with open(backup, "rb") as f:
    data = plistlib.load(f)
live = plistlib.loads(subprocess.run(
    ["defaults", "export", "com.vorssaint.utils", "-"], check=True, capture_output=True).stdout)

settings = data["settings"]
changed = sorted(k for k in settings if k in live and live[k] != settings[k])
for k in changed:
    settings[k] = live[k]
data["vorssaintBackupAppVersion"] = subprocess.run(
    ["/usr/libexec/PlistBuddy", "-c", "Print :CFBundleShortVersionString",
     "/Applications/Vorssaint.app/Contents/Info.plist"], check=True, capture_output=True, text=True).stdout.strip()

out = plistlib.dumps(data, fmt=plistlib.FMT_XML)
for path in targets:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + ".tmp"
    with open(tmp, "wb") as f:
        f.write(out)
    subprocess.run(["plutil", "-convert", "xml1", tmp], check=True)  # Apple's number format, as the app writes it
    os.chmod(tmp, 0o600)
    os.replace(tmp, path)
print("changed:", ", ".join(changed) or "nothing")
