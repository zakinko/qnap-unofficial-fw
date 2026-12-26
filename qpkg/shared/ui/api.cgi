#!/mnt/ext/opt/Python/bin/python
# The page's only way in.  Only an administrator who is logged in to QTS, and
# only from the page: a foreign page cannot send the X-Ufw header without a
# CORS preflight, which nobody here answers.
import json
import os
import re
import subprocess
import sys

UI = os.path.dirname(os.path.realpath(__file__))
sys.path.insert(0, os.path.dirname(UI))
sys.dont_write_bytecode = True
import ufw


def reply(status, data):
    sys.stdout.write("Status: %s\r\nContent-Type: application/json\r\n"
                     "Cache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\n\r\n%s"
                     % (status, json.dumps(data)))
    sys.exit(0)


def is_admin():
    m = re.search(r"(?:^|;\s*)NAS_SID=([A-Za-z0-9]{1,64})(?:;|$)", os.environ.get("HTTP_COOKIE", ""))
    if not m:
        return False
    # the CGI programs of QTS want their own directory
    p = subprocess.Popen(["/sbin/curl", "-q", "-s", "-m", "20", "-K", "-"],
                         stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    out = p.communicate(('url = "http://127.0.0.1:%s/cgi-bin/authLogin.cgi?sid=%s"'
                         % (port(), m.group(1))).encode())[0].decode("utf-8", "replace")
    return ("<authPassed><![CDATA[1]]></authPassed>" in out and
            "<isAdmin><![CDATA[1]]></isAdmin>" in out)


def port():
    p = ufw.getcfg("System", "Web Access Port")
    return p if re.match(r"[0-9]{1,5}\Z", p) else "8080"


def main():
    os.umask(0o077)
    if os.environ.get("REQUEST_METHOD") != "POST" or os.environ.get("HTTP_X_UFW") != "1":
        reply("403 Forbidden", {"error": "forbidden"})
    if not is_admin():
        reply("401 Unauthorized", {"error": "login"})
    try:
        n = int(os.environ.get("CONTENT_LENGTH") or 0)
        if not 0 < n <= 4096:
            raise ValueError
        q = json.loads(sys.stdin.read(n))
        do = q["do"]
    except (KeyError, TypeError, ValueError):
        reply("400 Bad Request", {"error": "bad request"})
    if not os.path.isdir(ufw.DATA):
        os.makedirs(ufw.DATA)
    try:
        if do != "status" and ufw.busy():
            raise ufw.Error("busy")
        if do == "check":
            ufw.locked(ufw.check)
        elif do == "config":
            repo, channel, token = q["repo"], q["channel"], q.get("token")
            ufw.locked(lambda: ufw.configure(str(repo), str(channel), q["auto"] is True,
                                             None if token is None else str(token)))
        elif do == "install":
            s = ufw.load(ufw.STATE, {})
            if not s.get("found") or q.get("version") != s["found"]["version"]:
                raise ufw.Error("the release changed, check again")
            ufw.spawn("install")
        elif do == "reboot":
            subprocess.Popen(["/bin/sh", "-c", "sleep 2; /sbin/reboot"], close_fds=True,
                             preexec_fn=os.setsid, stdin=open(os.devnull),
                             stdout=open(os.devnull, "w"), stderr=open(os.devnull, "w"))
        elif do != "status":
            raise ufw.Error("bad request")
        reply("200 OK", ufw.status())
    except ufw.Error as e:
        reply("200 OK", dict(ufw.status(), error=str(e)))
    except (KeyError, UnicodeError):
        reply("400 Bad Request", {"error": "bad request"})


main()
