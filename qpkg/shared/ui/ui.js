"use strict";
var T = {
en: { title: "Unofficial firmware", model: "Model", running: "Running", microcode: "CPU microcode", latest: "Latest release",
  check: "Check now", install: "Install", reboot: "Restart now", repo: "GitHub repository",
  release: "Releases only", beta: "Also beta releases",
  auto: "Look once an hour, download and build a new release by itself (installing stays a button)",
  token: "Access token (private repository only; leave empty to keep the current one)",
  save: "Save", none: "none", official: "official", uptodate: "installed", ready: "ready to install",
  untested: "This release was not tested on this model.",
  sure: "Install this firmware? Make a backup first. The NAS keeps running until you restart it.",
  sureboot: "Restart the NAS now?", rebooting: "Restarting. This takes several minutes.",
  app: "Updating this app", download: "Downloading the official firmware from QNAP",
  collect: "Collecting the board files", build: "Building the image", write: "Writing the boot disk",
  failed: "Failed", rebootstep: "Written. Restart the NAS to start the new firmware.",
  login: "Log in to the NAS as an administrator, then open this page again.",
  "not for this model": "This release is not for this model.", busy: "Another job is running.",
  "no release": "There is no release." },
ja: { title: "非公式ファームウェア", model: "機種", running: "動作中", microcode: "CPU の microcode", latest: "最新のリリース",
  check: "今すぐ確認", install: "インストール", reboot: "今すぐ再起動", repo: "GitHub のリポジトリ",
  release: "正式リリースだけ", beta: "ベータも使う",
  auto: "1 時間に 1 回確認し、新しいリリースを自動で取得して組み立てる (インストールはボタンで行う)",
  token: "アクセストークン (非公開リポジトリのときだけ。空のままなら今のものを使う)",
  save: "保存", none: "なし", official: "公式", uptodate: "インストール済み", ready: "インストールできます",
  untested: "このリリースは、この機種では試していません。",
  sure: "このファームウェアをインストールしますか? 先にバックアップを取ってください。再起動するまでは今のまま動きます。",
  sureboot: "NAS を今すぐ再起動しますか?", rebooting: "再起動しています。数分かかります。",
  app: "このアプリを更新しています", download: "QNAP から公式ファームウェアを取得しています",
  collect: "機種ごとの設定を集めています", build: "イメージを組み立てています", write: "起動ディスクに書いています",
  failed: "失敗しました", rebootstep: "書き込みました。再起動すると新しいファームウェアで起動します。",
  login: "NAS に管理者でログインしてから、このページを開き直してください。",
  "not for this model": "このリリースは、この機種用ではありません。", busy: "別の処理が動いています。",
  "no release": "リリースがありません。" }
};
var t = T[/^ja/.test(navigator.language) ? "ja" : "en"];
var state = null, timer = null, filled = false;

function $(id) { return document.getElementById(id); }
function show(id, on) { $(id).hidden = !on; }
function say(text) { $("error").textContent = text ? t[text] || text : ""; show("error", !!text); }

function call(body) {
	return fetch("api.cgi", { method: "POST", credentials: "same-origin",
	    headers: { "Content-Type": "application/json", "X-Ufw": "1" },
	    body: JSON.stringify(body) }).then(function (r) { return r.json(); }).then(function (s) {
		say(s.error);
		if (s.model !== undefined) draw(s);
		return s;
	});
}

function draw(s) {
	var f = s.found, j = s.job, done = f && s.installed.version === f.version;
	var working = s.busy && j && j.step !== "failed" && j.step !== "ready" && j.step !== "reboot";

	state = s;
	$("model").textContent = s.model;
	$("running").textContent = s.qts + " (" + (s.installed.version || t.official) + ")";
	var c = f && f.microcode && f.microcode[s.cpu];
	$("microcode").textContent = !s.microcode ? "-" : "0x" + s.microcode.toString(16) +
	    (c && parseInt(c.revision, 16) > s.microcode ? " \u2192 0x" + c.revision : "");
	$("latest").textContent = !f ? t.none : f.version + (f.prerelease ? " beta" : "") +
	    (done ? " (" + t.uptodate + ")" : s.ready === f.version ? " (" + t.ready + ")" : "");
	$("notes").textContent = f ? f.notes : "";
	if (s.why) say(s.why);
	show("untested", f && !s.why && f.tested.indexOf(s.model) < 0);
	show("job", working || (j && (j.step === "failed" || j.step === "reboot") && !done));
	if (j) $("step").textContent = j.step === "reboot" ? t.rebootstep :
	    (t[j.step] || j.step) + (j.error ? ": " + (t[j.error] || j.error) : "");
	show("bar", working);
	if (working && j.step === "download") { $("bar").max = j.size; $("bar").value = j.done || 0; }
	else $("bar").removeAttribute("value");
	var wait = j && j.step === "reboot" && !done;
	show("install", f && !s.why && !done && !working && !wait);
	show("reboot", wait && !s.busy);
	$("check").disabled = $("save").disabled = s.busy;
	if (!filled) {
		filled = true;
		$("repo").value = s.repo;
		$("auto").checked = s.auto;
		document.querySelector("input[name=ch][value=" + s.channel + "]").checked = true;
	}
	clearTimeout(timer);
	if (s.busy) timer = setTimeout(poll, 3000);
}

function poll() {
	call({ do: "status" }).catch(function () { timer = setTimeout(poll, 5000); });
}
function act(body) {
	return call(body).catch(function (e) { say(String(e.message)); });
}

document.querySelectorAll("[data-t]").forEach(function (e) { e.textContent = t[e.dataset.t]; });
document.title = t.title;
$("check").onclick = function () { $("check").disabled = true; act({ do: "check" }).then(function () { $("check").disabled = false; }); };
$("install").onclick = function () {
	if (!confirm(t.sure)) return;
	act({ do: "install", version: state.found.version }).then(function () { setTimeout(poll, 1500); });
};
$("reboot").onclick = function () {
	if (!confirm(t.sureboot)) return;
	act({ do: "reboot" }).then(function (s) { if (s && !s.error) say("rebooting"); });
};
$("save").onclick = function () {
	var b = { do: "config", repo: $("repo").value.trim(), auto: $("auto").checked,
	    channel: document.querySelector("input[name=ch]:checked").value };
	if ($("token").value) b.token = $("token").value.trim();
	act(b).then(function (s) { $("token").value = ""; if (s && !s.error) act({ do: "check" }); });
};
poll();
