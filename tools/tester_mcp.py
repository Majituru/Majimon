#!/usr/bin/env python3
"""Tester MCP sunucusu: oyunu TestBridge (game/autoload/test_bridge.gd) uzerinden bir MCP istemcisine (Claude) arac olarak sunar.

Yalnizca standart kutuphane: stdio'da satir basina bir JSON-RPC mesaji (MCP), oyunla 127.0.0.1 uzerinden satir basina bir
JSON. Oyunu kendisi baslatir (Godot, --test-bridge + --save-dir); kayitlar depo kokundeki .tester/ klasorundedir, oyuncunun
kendi kaydina dokunulmaz. Kayit: depo kokundeki .mcp.json. Ayrinti: docs/archive/TECHNICAL_details.md 4.26.
"""
import atexit
import base64
import json
import os
import shutil
import socket
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WORK = os.path.join(ROOT, ".tester")
GODOT = os.environ.get("GODOT", "/Applications/Godot.app/Contents/MacOS/Godot")
BRIDGE_VERSION = 3
PROTOCOL = "2024-11-05"
EVENT_TAIL = 40          # bir yanitta tek tek gosterilen en cok olay (fazlasi sayilir)
NOISY = ("run_state_changed", "chest_dropped", "boss_charge", "hero_skill_used")   # cok gelince yalnizca sayilan olaylar

STATE = {"proc": None, "sock": None, "file": None, "req": 0, "port": 0, "profile": "", "log": "", "shots": 0}

TOOLS = [
    {
        "name": "game_launch",
        "description": "Start the game for testing and hold it at its first screen (the game clock only runs during game_advance). "
                       "profile: name of the save folder under .tester/saves (kept between launches). fresh: delete that profile first "
                       "(a new player: Prologue, 0 Nodes). headless (default false): false opens the real game window, which the user "
                       "watches and which runs in real time (game_advance speed makes it faster); true has no window and no "
                       "screenshots, game time runs as fast as the machine allows (long balance runs). Startup takes ~25 s.",
        "inputSchema": {"type": "object", "properties": {
            "profile": {"type": "string", "default": "default"}, "fresh": {"type": "boolean", "default": False},
            "headless": {"type": "boolean", "default": False}}},
    },
    {
        "name": "game_stop",
        "description": "Quit the game (the profile's save stays on disk).",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "game_observe",
        "description": "What the player sees now, as data: screen, what the game waits for, open guide, profile; in a run: floor, HP, "
                       "Stamina, MonCoin, enemies, Boss, the right panel rows with prices and can_buy, Merchant wares, skills, Auto "
                       "switches; between runs: node_tree (can_buy / too_expensive, start floors). No game time passes.",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "game_advance",
        "description": "Let game time pass, then hold again. Stops when: `seconds` of game time are over ('time'); an event of `until` "
                       "fired (run_ended, floor_cleared, fight_cleared, boss_killed, boss_passed, card_earned, shop_offered, "
                       "chest_dropped, boss_charge, state:BOSS / state:FIGHT / ...); a condition of `until` holds (can_buy, hp<0.4, "
                       "moncoin>=500); or the game waits for the player (guide_open, card_open, prep, paused). The hand set with "
                       "game_hands plays while time runs. Returns stopped_by, elapsed game seconds, events and the new state.",
        "inputSchema": {"type": "object", "properties": {
            "seconds": {"type": "number", "default": 10}, "until": {"type": "array", "items": {"type": "string"}},
            "speed": {"type": "number", "description": "windowed game only: clock multiplier"},
            "real_limit": {"type": "number", "description": "real seconds after which the call returns anyway (default 60)"}}},
    },
    {
        "name": "game_hands",
        "description": "Set the hand that plays while time runs (only given fields change; off=true resets to a hand that does nothing). "
                       "cps: clicks per second on the monster nearest the hero (a person: 3-7). miss: share of clicks that land beside "
                       "the target. weak: [min,max] seconds to click a Boss weak point ([] = never). weak_miss: share of charges not "
                       "broken. chest: [min,max] seconds to open a chest ([] = never). skills: {nova|rally|guard: ready|boss|hp<0.5|off}. "
                       "skill_delay: [min,max]. seed: the hand's random seed. Returns the hand and its counters.",
        "inputSchema": {"type": "object", "properties": {
            "off": {"type": "boolean"}, "cps": {"type": "number"}, "jitter": {"type": "number"}, "miss": {"type": "number"},
            "weak": {"type": "array", "items": {"type": "number"}}, "weak_miss": {"type": "number"},
            "chest": {"type": "array", "items": {"type": "number"}}, "skills": {"type": "object"},
            "skill_delay": {"type": "array", "items": {"type": "number"}}, "seed": {"type": "integer"}}},
    },
    {
        "name": "game_act",
        "description": "Do one thing the player can do now (the function its button calls; fails with the reason when the button would "
                       "not work). Between runs: revive, next (click through a cutscene panel / the run end banner), continue (leave "
                       "Summary / cutscene / Rebirth screen to the Node Tree), buy_node {id, n}, respec, set_start_floor {floor}, "
                       "rebirth, buy_rb {id}, open_nodes, open_rebirth. In a run: start_floor, distribute (Revive stop), "
                       "buy_upgrade {line, mode}, buy_unit {class, mode}, evolve {class}, fuse {id}, open_cards, pick_card {id}, "
                       "reroll_cards, buy_ware {id}, skill {id}, click {x, y} (world point), retreat, set_auto {key, on}, "
                       "set_buy_mode {mode}, close_guide, set_guides {on}. mode: 1, 10 or -1 (Max). No game time passes.",
        "inputSchema": {"type": "object", "required": ["what"], "properties": {
            "what": {"type": "string"}, "id": {"type": "string"}, "n": {"type": "integer"}, "line": {"type": "string"},
            "class": {"type": "string"}, "mode": {"type": "integer"}, "floor": {"type": "integer"}, "key": {"type": "string"},
            "on": {"type": "boolean"}, "x": {"type": "number"}, "y": {"type": "number"}}},
    },
    {
        "name": "game_ui",
        "description": "The buttons and texts on screen now, as the player sees them: kind (button / label), text (a Node tile: its "
                       "inner labels joined), rect [x, y, w, h] in screen pixels (1280x720) and flags for what is wrong: disabled, "
                       "cut_off (crosses the screen edge), clipped (text does not fit), raw_key (an untranslated text key). kind: "
                       "buttons | labels | all. contains: only texts that have it. all=true: also rows outside the screen.",
        "inputSchema": {"type": "object", "properties": {
            "kind": {"type": "string", "default": "all"}, "contains": {"type": "string"}, "all": {"type": "boolean"}}},
    },
    {
        "name": "game_click",
        "description": "A real mouse click through the game's whole input path (unlike game_act, a covered, hidden or dead button "
                       "does nothing). text: the button with that text (nth picks among several, 0 first), or x, y: a screen point "
                       "(the battlefield too). button: left | right. double: a double click (buys a Node tile). Returns where it "
                       "clicked, `under` (what lay under the pointer), `pressed` (the button really fired) and the new state. "
                       "No game time passes; a ring shows the click in the window.",
        "inputSchema": {"type": "object", "properties": {
            "text": {"type": "string"}, "nth": {"type": "integer"}, "x": {"type": "number"}, "y": {"type": "number"},
            "button": {"type": "string"}, "double": {"type": "boolean"}}},
    },
    {
        "name": "game_key",
        "description": "A real key press through the game's input path. key: a key name (Escape, Q, W, E, Space, 1...). "
                       "Returns the new state. No game time passes.",
        "inputSchema": {"type": "object", "required": ["key"], "properties": {"key": {"type": "string"}}},
    },
    {
        "name": "game_screenshot",
        "description": "A picture of the game window as it is drawn now (windowed game only), returned as an image and saved "
                       "under .tester/shots. For what data cannot show: overlapping elements, wrong art, colours, layout.",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "game_log",
        "description": "Tail of the game's own log (engine errors, script errors, warnings): the place to look for bugs the state "
                       "does not show. errors_only (default true) keeps only error / warning lines and the line after each.",
        "inputSchema": {"type": "object", "properties": {
            "errors_only": {"type": "boolean", "default": True}, "lines": {"type": "integer", "default": 40}}},
    },
]


def running():
    """Oyun sureci ayakta mi."""
    return STATE["proc"] is not None and STATE["proc"].poll() is None


def stop():
    """Oyunu kapatir: once kopruden 'quit', sonra gerekirse sureci sonlandirir."""
    if STATE["sock"] is not None:
        try:
            send("quit", timeout=5)
        except Exception:
            pass
        try:
            STATE["sock"].close()
        except OSError:
            pass
    if STATE["proc"] is not None:
        try:
            STATE["proc"].wait(timeout=5)
        except subprocess.TimeoutExpired:
            STATE["proc"].kill()
    STATE.update(proc=None, sock=None, file=None)


def send(cmd, timeout=660, **args):
    """Kopruye bir komut yollar ve yanitini bekler (advance uzun surebilir; kopru real_limit ile kendisi doner)."""
    if STATE["sock"] is None:
        raise RuntimeError("the game is not running; call game_launch first")
    STATE["req"] += 1
    args.update(req=STATE["req"], cmd=cmd)
    STATE["sock"].settimeout(timeout)
    STATE["file"].write((json.dumps(args) + "\n").encode())
    STATE["file"].flush()
    line = STATE["file"].readline()
    if not line:
        raise RuntimeError("the game closed the connection (see game_log)")
    out = json.loads(line)
    out.pop("req", None)
    return out


def free_port():
    """Bos bir yerel port."""
    s = socket.socket()
    s.bind(("127.0.0.1", 0))
    port = s.getsockname()[1]
    s.close()
    return port


def launch(profile="default", fresh=False, headless=False):
    """Oyunu baslatir, kopruye baglanir ve ilk durumu dondurur."""
    if running():
        raise RuntimeError("the game is already running (profile '%s'); game_stop first" % STATE["profile"])
    if not os.path.exists(GODOT):
        raise RuntimeError("Godot not found at %s (set the GODOT environment variable)" % GODOT)
    name = "".join(c for c in str(profile) if c.isalnum() or c in "-_") or "default"
    save = os.path.join(WORK, "saves", name)
    if fresh and os.path.isdir(save):
        shutil.rmtree(save)
    os.makedirs(save, exist_ok=True)
    os.makedirs(os.path.join(WORK, "logs"), exist_ok=True)
    log = os.path.join(WORK, "logs", "game_%s.log" % name)
    port = free_port()
    cmd = [GODOT]
    if headless:
        cmd += ["--headless", "--fixed-fps", "60"]
    cmd += ["--log-file", log, "--path", os.path.join(ROOT, "game"), "--", "--test-bridge=%d" % port, "--save-dir=" + save]
    STATE["proc"] = subprocess.Popen(cmd, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    STATE.update(port=port, profile=name, log=log, req=0)
    deadline = time.time() + 120
    while True:
        if STATE["proc"].poll() is not None:
            STATE["proc"] = None
            raise RuntimeError("the game exited while starting (see %s)" % log)
        try:
            STATE["sock"] = socket.create_connection(("127.0.0.1", port), timeout=2)
            break
        except OSError:
            if time.time() > deadline:
                stop()
                raise RuntimeError("the game did not open its bridge within 120 s (see %s)" % log)
            time.sleep(0.3)
    STATE["file"] = STATE["sock"].makefile("rwb")
    hello = send("hello", timeout=30)
    if int(hello.get("version", 0)) != BRIDGE_VERSION:
        stop()
        raise RuntimeError("bridge version %s, this server expects %d" % (hello.get("version"), BRIDGE_VERSION))
    out = send("observe", timeout=30)
    out["launched"] = {"profile": name, "headless": headless, "godot": hello.get("godot"), "save_dir": save, "log": log}
    return out


def tidy(out):
    """Yaniti kisaltir: olaylar cok ise gurultulu olanlar sayilir, kalanlarin sonu gosterilir."""
    ev = out.get("events")
    if isinstance(ev, list) and len(ev) > EVENT_TAIL:
        counts = {}
        for e in ev:
            counts[e["event"]] = counts.get(e["event"], 0) + 1
        keep = [e for e in ev if e["event"] not in NOISY]
        out["event_counts"] = counts
        out["events"] = keep[-EVENT_TAIL:]
        if len(keep) > EVENT_TAIL:
            out["events_note"] = "only the last %d of %d events are listed (see event_counts)" % (EVENT_TAIL, len(ev))
    return out


def game_log(errors_only=True, lines=40):
    """Oyun gunlugunun sonu; errors_only ise yalnizca hata / uyari satirlari ve ardindaki satir."""
    path = STATE["log"]
    if not path or not os.path.exists(path):
        return {"log": path, "lines": [], "note": "no log yet"}
    with open(path, errors="replace") as f:
        rows = f.read().splitlines()
    if errors_only:
        keep = []
        for i, row in enumerate(rows):
            if any(k in row for k in ("ERROR", "WARNING", "SCRIPT ERROR", "Parse Error")):
                keep.append(row)
                if i + 1 < len(rows):
                    keep.append(rows[i + 1])
        rows = keep
    return {"log": path, "total": len(rows), "lines": rows[-int(lines):]}


def call(name, a):
    """Bir araci calistirir; sonuc JSON'a cevrilecek bir sozluktur."""
    if name == "game_launch":
        return launch(a.get("profile", "default"), bool(a.get("fresh", False)), bool(a.get("headless", False)))
    if name == "game_stop":
        was = running()
        stop()
        return {"stopped": was}
    if name == "game_log":
        return game_log(bool(a.get("errors_only", True)), int(a.get("lines", 40)))
    if not running():
        STATE.update(proc=None, sock=None, file=None)
        raise RuntimeError("the game is not running; call game_launch first")
    if name == "game_observe":
        return tidy(send("observe"))
    if name == "game_advance":
        args = {k: a[k] for k in ("seconds", "until", "speed", "real_limit") if a.get(k) is not None}
        args.setdefault("seconds", 10)
        return tidy(send("advance", **args))
    if name == "game_ui":
        return send("ui", **a)
    if name == "game_click":
        return tidy(send("ui_click", **a))
    if name == "game_key":
        return tidy(send("ui_key", **a))
    if name == "game_screenshot":
        os.makedirs(os.path.join(WORK, "shots"), exist_ok=True)
        STATE["shots"] += 1
        path = os.path.join(WORK, "shots", "%s_%03d.png" % (STATE["profile"], STATE["shots"]))
        return send("screenshot", path=path)
    if name == "game_hands":
        return send("hands", **a)
    if name == "game_act":
        return tidy(send("act", **a))
    raise RuntimeError("unknown tool: " + name)


def handle(msg):
    """Bir JSON-RPC mesajini isler; bildirimler icin None doner."""
    method = msg.get("method", "")
    mid = msg.get("id")
    if method == "initialize":
        want = (msg.get("params") or {}).get("protocolVersion") or PROTOCOL
        result = {"protocolVersion": want, "capabilities": {"tools": {}},
                  "serverInfo": {"name": "majimon-tester", "version": "0.2.0"},
                  "instructions": "Plays the Majimon game through its test bridge. game_launch first; game time only passes in "
                                  "game_advance; decide, act, then advance. The hand (game_hands) does the clicking. game_ui / game_click / "
                                  "game_key / game_screenshot test the screen itself."}
    elif method == "ping":
        result = {}
    elif method == "tools/list":
        result = {"tools": TOOLS}
    elif method == "tools/call":
        p = msg.get("params") or {}
        try:
            out = call(p.get("name", ""), p.get("arguments") or {})
            bad = out.get("ok") is False
            content = [{"type": "text", "text": json.dumps(out, separators=(",", ":"))}]
            if p.get("name") == "game_screenshot" and not bad and os.path.exists(out.get("path", "")):
                with open(out["path"], "rb") as f:
                    content.append({"type": "image", "data": base64.b64encode(f.read()).decode(), "mimeType": "image/png"})
            result = {"content": content, "isError": bad}
        except Exception as e:   # the tool's error goes back as text; the server stays up
            result = {"content": [{"type": "text", "text": "error: %s" % e}], "isError": True}
    elif mid is None:
        return None   # a notification (notifications/initialized, cancelled...)
    else:
        return {"jsonrpc": "2.0", "id": mid, "error": {"code": -32601, "message": "method not found: " + method}}
    return {"jsonrpc": "2.0", "id": mid, "result": result}


def main():
    """stdio dongusu: satir basina bir JSON-RPC mesaji."""
    atexit.register(stop)
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            reply = handle(json.loads(line))
        except Exception as e:
            reply = {"jsonrpc": "2.0", "id": None, "error": {"code": -32700, "message": str(e)}}
        if reply is not None:
            sys.stdout.write(json.dumps(reply) + "\n")
            sys.stdout.flush()


if __name__ == "__main__":
    main()
