# mkmanifest.py CURRENT.json APP.qpkg VERSION
# The manifest of a release: what CURRENT.json says, plus the app next to it.
import hashlib
import json
import os
import sys

src, app, version = sys.argv[1:]
m = json.load(open(src))
m["format"] = 1
m["version"] = version if version.lstrip("h")[:1].isdigit() else "0-test"
m["app"] = {
    "version": open("qpkg/shared/VERSION").read().strip(),
    "size": os.path.getsize(app),
    "sha256": hashlib.sha256(open(app, "rb").read()).hexdigest(),
}
json.dump(m, sys.stdout, indent=1, sort_keys=True)
print()
