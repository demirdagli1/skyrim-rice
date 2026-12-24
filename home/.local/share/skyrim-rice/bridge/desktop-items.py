#!/usr/bin/env python3
"""List ~/Masaüstü for the orbit view as JSON: name, path, ring, icon."""
import configparser, json, os, sys

DESK = os.path.expanduser("~/Masaüstü")
IMAGES = {"png", "jpg", "jpeg", "webp", "gif", "bmp", "svg"}
DOCS = {"md", "txt", "pdf", "doc", "docx", "odt", "rtf", "tex", "csv", "xlsx", "ods", "pptx", "odp"}

items = []
for name in sorted(os.listdir(DESK), key=str.casefold):
    if name.startswith("."):
        continue
    path = os.path.join(DESK, name)
    ext = name.rsplit(".", 1)[-1].lower() if "." in name else ""
    item = {"name": name, "path": path, "icon": ""}
    if os.path.isdir(path):
        item["ring"] = "folders"
    elif ext in IMAGES:
        item["ring"] = "images"
    elif ext in DOCS:
        item["ring"] = "docs"
    elif ext == "desktop":
        item["ring"] = "apps"
        cp = configparser.ConfigParser(interpolation=None, strict=False)
        try:
            cp.read(path, encoding="utf-8")
            e = cp["Desktop Entry"]
            item["name"] = e.get("Name[tr]") or e.get("Name") or name[:-8]
            item["icon"] = e.get("Icon", "")
        except Exception:
            item["name"] = name[:-8]
    else:
        item["ring"] = "other"
    items.append(item)
json.dump(items, sys.stdout, ensure_ascii=False)
