#!/mnt/ext/opt/Python/bin/python
# ufw.py status|check|auto|install
# Look for a release on GitHub, build the image out of the official one, hand
# it to update.sh of QTS.  Python 2.7, the one that comes with QTS.
import errno
import fcntl
import hashlib
import json
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.environ.get("UFW_DATA", os.path.join(HERE, "data"))
CONF = os.path.join(DATA, "config.json")
TOKEN = os.path.join(DATA, "token")
STATE = os.path.join(DATA, "state.json")
LOCK = os.path.join(DATA, "lock")
LOG = os.path.join(DATA, "log")
WORK = os.path.join(DATA, "work")
IMAGE = os.path.join(DATA, "update.img")
QPKG = "UnofficialFW"
FORMAT = 1
DEFAULTS = {"repo": "zakinko/qnap-unofficial-fw", "channel": "release", "auto": True}
API = "https://api.github.com/repos/"
APP_REPO = DEFAULTS["repo"]	# the app comes from here, whatever repo is set
RE_REPO = re.compile(r"[A-Za-z0-9][A-Za-z0-9-]{0,38}/[A-Za-z0-9._-]{1,100}\Z")
RE_TOKEN = re.compile(r"[A-Za-z0-9_]{20,255}\Z")
RE_SHA = re.compile(r"[0-9a-f]{64}\Z")
RE_URL = re.compile(r"https://([a-z0-9-]+\.)*qnap\.com(\.tw)?/[A-Za-z0-9._/%-]+\.zip\Z")
RE_CPU = re.compile(r"[0-9a-f]{2}-[0-9a-f]{2}-[0-9a-f]{2}\Z")
RE_UCODE = re.compile(r"https://raw\.githubusercontent\.com/intel/"
                      r"Intel-Linux-Processor-Microcode-Data-Files/"
                      r"microcode-[0-9]{8}[a-z]?/intel-ucode/([0-9a-f-]{8})\Z")
RE_UCODE_AMD = re.compile(r"https://git\.kernel\.org/pub/scm/linux/kernel/git/firmware/"
                          r"linux-firmware\.git/plain/amd-ucode/"
                          r"microcode_amd_(fam[0-9a-f]{2}h)\.bin\?h=[0-9]{8}\Z")
RE_WORD = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]{0,40}\Z")
RE_VER = re.compile(r"h?[0-9][0-9A-Za-z.-]{0,40}\Z")
NEED = 3 * 1024 ** 3	# zip, unpacked image, the new image

lock_fd = -1


class Error(Exception):
    pass


def load(path, default):
    try:
        with open(path) as f:
            return json.load(f)
    except (IOError, ValueError):
        return default


def save(path, data, mode=0o600):
    tmp = "%s.%d" % (path, os.getpid())
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, mode)
    with os.fdopen(fd, "w") as f:
        f.write(data if isinstance(data, str) else json.dumps(data))
    os.rename(tmp, path)


def config():
    c = dict(DEFAULTS)
    c.update(load(CONF, {}))
    return c


def configure(repo, channel, auto=True, token=None):
    if not RE_REPO.match(repo) or channel not in ("release", "beta"):
        raise Error("bad setting")
    if token and not RE_TOKEN.match(token):
        raise Error("bad token")
    # a token belongs to one repository, do not send it to another one
    if repo != config()["repo"] or token == "":
        if os.path.exists(TOKEN):
            os.unlink(TOKEN)
    save(CONF, {"repo": repo, "channel": channel, "auto": bool(auto)})
    if token:
        save(TOKEN, token)
    save(STATE, {})
    drop_image()


def drop_image():
    if os.path.exists(IMAGE):
        os.unlink(IMAGE)


def getcfg(section, key):
    p = subprocess.Popen(["/sbin/getcfg", section, key], stdout=subprocess.PIPE)
    return p.communicate()[0].decode("utf-8", "replace").strip()


def display_name():
    p = subprocess.Popen(["/sbin/getsysinfo", "model"], stdout=subprocess.PIPE)
    return p.communicate()[0].decode("utf-8", "replace").strip()


def installed():
    d = {}
    try:
        with open("/etc/unofficial-fw.build") as f:
            for l in f:
                k, _, v = l.strip().partition("=")
                d[k] = v
    except IOError:
        pass
    return d


def curl(url, out, github, accept=None, limit=0, resume=False):
    """Fetch url into out.  The token goes in through stdin, not argv."""
    cfg = ['url = "%s"' % url]
    if github:
        cfg.append('header = "X-GitHub-Api-Version: 2022-11-28"')
        if accept:
            cfg.append('header = "Accept: %s"' % accept)
        try:
            # the token is for the repository that is set, not for APP_REPO
            if not url.startswith(API + config()["repo"] + "/"):
                raise IOError
            with open(TOKEN) as f:
                # oauth2-bearer is not sent on to another host at a redirect
                cfg.append('oauth2-bearer = "%s"' % f.read().strip())
        except IOError:
            pass
    cmd = ["/sbin/curl", "-q", "-sSfL", "--proto", "=https", "--proto-redir", "=https",
           "-A", "unofficial-fw", "--connect-timeout", "20",
           "--speed-limit", "1000", "--speed-time", "60", "-o", out, "-K", "-"]
    if limit:
        cmd += ["--max-filesize", str(limit)]
    if resume:
        cmd += ["-C", "-"]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.PIPE)
    err = p.communicate("\n".join(cfg).encode())[1].decode("utf-8", "replace").strip()
    if p.returncode:
        raise Error("download failed: %s" % err[:200])


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def fetch(url, path, digest, size, github=False, accept=None):
    """Fetch a file whose digest is known, going on where it stopped."""
    if os.path.exists(path) and sha256(path) == digest:
        return
    part = path + ".part"
    if os.path.exists(part) and os.path.getsize(part) >= size:
        os.unlink(part)
    curl(url, part, github, accept, size, resume=not github)
    if sha256(part) != digest:
        os.unlink(part)
        raise Error("the checksum of %s does not match" % os.path.basename(path))
    os.rename(part, path)


def manifest_ok(m):
    """Everything in here ends up in a command or a page: check it all once."""
    o, a, r = m["official"], m.get("app"), m["recipe"]
    if a and not (RE_VER.match(a["version"]) and RE_SHA.match(a["sha256"]) and
                  0 < int(a["size"]) < 64 * 1024 ** 2):
        return False
    for cpu, c in m.get("microcode", {}).items():
        u = RE_UCODE_AMD.match(c["url"])
        if u:			# one file for the family, so it has no revision
            if cpu != "amd-" + u.group(1) or not RE_SHA.match(c["sha256"]):
                return False
            continue
        u = RE_UCODE.match(c["url"])
        if not (RE_CPU.match(cpu) and u and u.group(1) == cpu and
                RE_SHA.match(c["sha256"]) and 0 < int(c["revision"], 16) < 1 << 32):
            return False
    words = [r[k] for k in ("base_model", "model", "base_platform", "platform")]
    words += r["drop"] + m["names"] + m["tested"] + m["runs_on"]
    return (m["format"] == FORMAT and RE_VER.match(m["version"]) and
            RE_URL.match(o["url"]) and RE_SHA.match(o["sha256"]) and
            0 < int(o["size"]) < 4 * 1024 ** 3 and all(RE_WORD.match(w) for w in words))


def newest(repo, channel):
    """The manifest of the newest release of the channel, or None."""
    tmp = os.path.join(DATA, "releases.json")
    curl(API + repo + "/releases?per_page=30", tmp, True,
         "application/vnd.github+json", 4 << 20)
    found = None
    # GitHub sorts by the date of the commit; the newest is the last published
    releases = [r for r in load(tmp, []) if not r["draft"]]
    for r in sorted(releases, key=lambda r: r["published_at"], reverse=True):
        if r["prerelease"] and channel != "beta":
            continue
        assets = dict((a["name"], a) for a in r["assets"])
        if "manifest.json" not in assets:
            continue
        curl(API + "%s/releases/assets/%d" % (repo, int(assets["manifest.json"]["id"])),
             tmp, True, "application/octet-stream", 1 << 16)
        m = load(tmp, {})
        try:
            if not manifest_ok(m):
                raise ValueError
        except (KeyError, TypeError, ValueError):
            raise Error("the manifest of %s is not usable" % r["tag_name"][:40])
        if m.get("app"):
            if QPKG + ".qpkg" not in assets:
                raise Error("%s has no app" % r["tag_name"][:40])
            m["app"]["id"] = int(assets[QPKG + ".qpkg"]["id"])
            m["app"]["repo"] = repo
        m["prerelease"] = bool(r["prerelease"])
        m["notes"] = (r["body"] or "")[:4000]
        found = m
        break
    os.unlink(tmp)
    return found


def check():
    """Find the newest release of the channel and keep it in STATE."""
    c = config()
    found = newest(c["repo"], c["channel"])
    if found and c["repo"] != APP_REPO:
        common = newest(APP_REPO, c["channel"])
        if common and common.get("app"):
            found["app"] = common["app"]
    s = load(STATE, {})
    if (s.get("found") or {}).get("version") != (found or {}).get("version"):
        s = {}
        drop_image()
    s.update(checked=int(time.time()), found=found)
    save(STATE, s)
    return found


def suits():
    """Say why the found release cannot go on this NAS, or None."""
    m = load(STATE, {}).get("found")
    if not m:
        return "no release"
    if getcfg("System", "Model") not in m["runs_on"]:
        return "not for this model"
    if display_name() not in m["names"]:
        return "not for this model"
    return None


def cpu():
    """The microcode file of the CPU, as the release names it, and the revision
    that runs.  Intel has a file for each CPU, AMD one for each family."""
    d = {}
    with open("/proc/cpuinfo") as f:
        for l in f:
            k, _, v = l.partition(":")
            d.setdefault(k.strip(), v.strip())
    revision = int(d.get("microcode", "0"), 16)
    if d.get("vendor_id") == "GenuineIntel":
        return ("%02x-%02x-%02x" % tuple(int(d[k]) for k in ("cpu family", "model", "stepping")),
                revision)
    if d.get("vendor_id") == "AuthenticAMD":
        return "amd-fam%02xh" % int(d["cpu family"]), revision
    return None, None


def app_version():
    with open(os.path.join(HERE, "VERSION")) as f:
        return f.read().strip()


def say(step, **kw):
    s = load(STATE, {})
    s["job"] = dict(step=step, time=int(time.time()), **kw)
    save(STATE, s)
    print("%s %s %s" % (time.strftime("%F %T"), step, kw or ""))
    sys.stdout.flush()


def run(*cmd):
    if subprocess.call(cmd):
        raise Error("%s failed, see the log" % os.path.basename(cmd[1]))


def update_app(m, again):
    """The recipe comes with the app, so the app has to be the right one."""
    q = os.path.join(DATA, QPKG + ".qpkg")
    a = m["app"]
    if os.environ.get("UFW_AGAIN"):
        raise Error("the app did not change to %s" % a["version"])
    say("app")
    fetch(API + "%s/releases/assets/%d" % (a["repo"], a["id"]), q, a["sha256"],
          a["size"], True, "application/octet-stream")
    if subprocess.call(["/bin/sh", q]) not in (0, 10):
        raise Error("installing the app failed")
    os.unlink(q)
    drop_image()		# the old app built it
    if app_version() != a["version"]:
        raise Error("the app did not change to %s" % a["version"])
    os.environ["UFW_AGAIN"] = "1"
    os.environ["UFW_LOCK_FD"] = str(lock_fd)
    fcntl.fcntl(lock_fd, fcntl.F_SETFD, 0)
    me = os.path.join(HERE, "ufw.py")
    os.execv(sys.executable, [sys.executable, me, again])


def prepare(again):
    """Download and build; the image is left in IMAGE.  Changes nothing else."""
    why = suits()
    if why:
        raise Error(why)
    s = load(STATE, {})
    m = s["found"]
    if s.get("ready") == m["version"] and os.path.exists(IMAGE):
        return
    if m.get("app") and app_version() != m["app"]["version"]:
        update_app(m, again)
    st = os.statvfs(DATA)
    if st.f_bavail * st.f_frsize < NEED:
        raise Error("needs 3 GB of free space")
    o, r = m["official"], m["recipe"]
    z = os.path.join(DATA, os.path.basename(o["url"]))
    os.environ.update({"UFW_RELEASE": str(m["version"]),
                       "UFW_BASE_MODEL": str(r["base_model"]), "UFW_MODEL": str(r["model"]),
                       "UFW_BASE_PLATFORM": str(r["base_platform"]),
                       "UFW_PLATFORM": str(r["platform"]), "UFW_DROP": str(" ".join(r["drop"]))})
    c = m.get("microcode", {}).get(cpu()[0])
    os.environ.update({"UFW_UCODE_URL": str(c["url"]) if c else "",
                       "UFW_UCODE_SHA256": str(c["sha256"]) if c else ""})
    try:
        say("download", size=o["size"], file=os.path.basename(z) + ".part")
        fetch(o["url"], z, o["sha256"], o["size"])
        say("collect")
        run("/bin/sh", os.path.join(HERE, "collect.sh"))
        say("build")
        run("/bin/sh", os.path.join(HERE, "build.sh"), z, WORK, IMAGE + ".new")
        os.rename(IMAGE + ".new", IMAGE)
    finally:
        subprocess.call(["/bin/rm", "-rf", WORK, IMAGE + ".new"])
    os.unlink(z)
    s = load(STATE, {})
    s["ready"] = m["version"]
    save(STATE, s)
    say("ready")


def install():
    prepare("install")
    say("write")
    try:
        run("/bin/sh", os.path.join(HERE, "apply.sh"), IMAGE)
    finally:
        drop_image()		# update.sh takes the file away as well
    say("reboot")


def auto():
    """Once an hour from cron.  Never writes the boot disk, never reboots."""
    if not config()["auto"]:
        return
    m = check()
    if m and m.get("app") and app_version() != m["app"]["version"]:
        update_app(m, "auto")
    if not m or suits() or installed().get("version") == m["version"]:
        return
    if load(STATE, {}).get("ready") == m["version"] and os.path.exists(IMAGE):
        return
    prepare("auto")
    subprocess.call(["/sbin/log_tool", "-t", "0", "-a",
                     "[Unofficial Firmware] %s is ready to install. Open the app to install it."
                     % str(m["version"])])


def locked(fn):
    # Only update_app hands the lock on, over exec.  Nobody else may get it:
    # update.sh leaves processes behind that would hold it for ever.
    global lock_fd
    old = os.environ.pop("UFW_LOCK_FD", None)
    lock_fd = int(old) if old else os.open(LOCK, os.O_RDWR | os.O_CREAT, 0o600)
    fcntl.fcntl(lock_fd, fcntl.F_SETFD, fcntl.FD_CLOEXEC)
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except IOError as e:
        os.close(lock_fd)
        if e.errno in (errno.EAGAIN, errno.EACCES):
            raise Error("busy")
        raise
    try:
        return fn()
    finally:
        os.close(lock_fd)


def busy():
    try:
        fd = os.open(LOCK, os.O_RDWR | os.O_CREAT, 0o600)
        try:
            fcntl.flock(fd, fcntl.LOCK_SH | fcntl.LOCK_NB)
        finally:
            os.close(fd)
    except IOError:
        return True
    return False


def status():
    s = load(STATE, {})
    c = config()
    name, revision = cpu()
    job = s.get("job")
    if job and job.get("file") and job["step"] == "download":
        try:
            job["done"] = os.path.getsize(os.path.join(DATA, os.path.basename(job["file"])))
        except OSError:
            job["done"] = 0
    return {"busy": busy(), "job": job, "found": s.get("found"), "checked": s.get("checked"),
            "why": suits() if s.get("found") else None, "repo": c["repo"],
            "channel": c["channel"], "auto": c["auto"],
            "ready": s.get("ready") if os.path.exists(IMAGE) else None, "token": os.path.exists(TOKEN), "app": app_version(),
            "cpu": name, "microcode": revision,
            "model": display_name(), "installed": installed(),
            "qts": "%s.%s" % (getcfg("System", "Version"), getcfg("System", "Number"))}


def spawn(cmd):
    """Run ourselves in the background, away from the web server."""
    with open(os.devnull) as null, open(LOG, "a") as log:
        subprocess.Popen([sys.executable, os.path.abspath(__file__), cmd], stdin=null,
                         stdout=log, stderr=log, close_fds=True, preexec_fn=os.setsid)


def main():
    os.umask(0o077)
    if not os.path.isdir(DATA):
        os.makedirs(DATA)
    cmd = sys.argv[1] if len(sys.argv) == 2 else ""
    if cmd == "status":
        print(json.dumps(status(), indent=1, sort_keys=True))
    elif cmd == "check":
        print(json.dumps(locked(check), indent=1, sort_keys=True))
    elif cmd in ("install", "auto"):
        try:
            locked(install if cmd == "install" else auto)
        except Error as e:
            if str(e) != "busy":
                say("failed", error=str(e))
            raise
        except Exception as e:
            say("failed", error="%s, see the log" % type(e).__name__)
            raise
    else:
        raise Error("usage: ufw.py status|check|auto|install")


if __name__ == "__main__":
    try:
        main()
    except Error as e:
        sys.exit("ufw.py: %s" % e)
