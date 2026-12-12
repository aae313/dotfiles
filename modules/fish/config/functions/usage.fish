function usage --description "Show current usage limits for Codex, Claude, and Antigravity"
    command python3 -c '
import concurrent.futures
import json
import os
import select
import subprocess
import sys
import time
import urllib.error
import urllib.request
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

TIMEOUT = 15.0
BERLIN = ZoneInfo("Europe/Berlin")
ESC = chr(27)
USE_COLOR = sys.stdout.isatty() and "NO_COLOR" not in os.environ


@dataclass(frozen=True)
class LimitRow:
    bucket: str
    window: str
    remaining: int | None
    resets_at: datetime | None


def style(code: str, text: str) -> str:
    if not USE_COLOR:
        return text
    return f"{ESC}[{code}m{text}{ESC}[0m"


def parse_iso_utc(raw: str | None) -> datetime | None:
    if not raw:
        return None
    dt = datetime.fromisoformat(raw)
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    if dt.timestamp() <= 0:
        return None
    return dt.astimezone(BERLIN)


def format_reset(resets_at: datetime | None, now: datetime) -> str:
    if resets_at is None:
        return style("2", "—")

    seconds = int((resets_at - now).total_seconds())
    if seconds <= 0:
        rel = "now"
    else:
        days, rem = divmod(seconds, 86400)
        hours, rem = divmod(rem, 3600)
        minutes = rem // 60
        if days > 0:
            rel = f"{days}d {hours}h"
        elif hours > 0:
            rel = f"{hours}h {minutes}m"
        else:
            rel = f"{minutes}m"

    stamp = resets_at.strftime("%d.%m.%Y %H:%M %Z")
    return style("2", f"resets {stamp} ({rel})")


def format_remaining(remaining: int | None) -> str:
    if remaining is None:
        return style("2", "   N/A   ")
    text = f"{remaining:3d}% left"
    if remaining < 20:
        return style("31", text)
    if remaining < 50:
        return style("33", text)
    return style("32", text)


def fetch_codex() -> list[LimitRow]:
    proc = subprocess.Popen(
        ["codex", "app-server"],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
    )
    assert proc.stdin is not None and proc.stdout is not None
    deadline = time.monotonic() + TIMEOUT
    fd = proc.stdout.fileno()
    buf = bytearray()

    def send(message: dict) -> None:
        proc.stdin.write((json.dumps(message) + "\n").encode("utf-8"))
        proc.stdin.flush()

    def receive(request_id: int) -> dict:
        while True:
            while b"\n" in buf:
                line, _, rest = buf.partition(b"\n")
                buf[:] = rest
                message = json.loads(line.decode("utf-8"))
                if message.get("id") == request_id:
                    if "error" in message:
                        raise RuntimeError(str(message["error"]))
                    return message["result"]

            remaining = deadline - time.monotonic()
            if remaining <= 0:
                raise TimeoutError("timed out waiting for codex app-server")
            ready, _, _ = select.select([fd], [], [], remaining)
            if not ready:
                raise TimeoutError("timed out waiting for codex app-server")
            chunk = os.read(fd, 65536)
            if not chunk:
                raise RuntimeError("codex app-server closed connection")
            buf.extend(chunk)

    try:
        send({
            "id": 0,
            "method": "initialize",
            "params": {"clientInfo": {"name": "usage", "version": "1.0"}},
        })
        receive(0)
        send({"method": "initialized", "params": {}})
        send({"id": 1, "method": "account/rateLimits/read"})
        result = receive(1)
    finally:
        proc.stdin.close()
        proc.terminate()
        try:
            proc.wait(timeout=2)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.wait()

    limits = result.get("rateLimitsByLimitId") or {"codex": result["rateLimits"]}
    rows: list[LimitRow] = []
    for limit_id, bucket in limits.items():
        if not bucket:
            continue
        bucket_name = bucket.get("limitName") or limit_id
        for key in ("primary", "secondary"):
            window = bucket.get(key)
            if not window:
                continue
            minutes = window["windowDurationMins"]
            label = {300: "Five Hour", 10080: "Weekly"}.get(minutes, f"{minutes} min")
            remaining = max(0, min(100, round(100 - window["usedPercent"])))
            resets_at = (
                datetime.fromtimestamp(window["resetsAt"], tz=timezone.utc).astimezone(BERLIN)
                if window.get("resetsAt")
                else None
            )
            rows.append(LimitRow(bucket_name, label, remaining, resets_at))

    return rows


def claude_version() -> str:
    try:
        result = subprocess.run(
            ["claude", "--version"],
            capture_output=True,
            text=True,
            timeout=5,
            check=False,
        )
        parts = result.stdout.strip().split()
        if parts:
            return parts[0]
    except OSError:
        pass
    return "0.0.0"


def fetch_claude() -> list[LimitRow]:
    config_dir = Path(os.environ.get("CLAUDE_CONFIG_DIR") or Path.home() / ".claude")
    creds_path = config_dir / ".credentials.json"
    if not creds_path.is_file():
        raise RuntimeError(f"missing credentials: {creds_path}")

    creds = json.loads(creds_path.read_text(encoding="utf-8"))
    oauth = creds.get("claudeAiOauth") or {}
    token = oauth.get("accessToken")
    if not token:
        raise RuntimeError("missing OAuth access token (run claude auth login)")

    request = urllib.request.Request(
        "https://api.anthropic.com/api/oauth/usage",
        headers={
            "Authorization": f"Bearer {token}",
            "anthropic-beta": "oauth-2025-04-20",
            "User-Agent": f"claude-code/{claude_version()}",
            "Accept": "application/json",
        },
    )

    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
            data = json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as error:
        if error.code in (401, 403):
            raise RuntimeError("OAuth token expired or unauthorized (run claude to refresh)") from None
        if error.code == 429:
            raise RuntimeError("rate limited by Anthropic usage endpoint (HTTP 429)") from None
        raise RuntimeError(f"HTTP {error.code}: {error.reason}") from None

    specs = (
        ("five_hour", "claude", "Five Hour"),
        ("seven_day", "claude", "Weekly"),
        ("seven_day_opus", "claude (opus)", "Weekly"),
        ("seven_day_sonnet", "claude (sonnet)", "Weekly"),
    )
    rows: list[LimitRow] = []
    for key, bucket_name, window_label in specs:
        entry = data.get(key)
        if not isinstance(entry, dict) or entry.get("utilization") is None:
            continue
        remaining = max(0, min(100, round(100 - float(entry["utilization"]))))
        resets_at = parse_iso_utc(entry.get("resets_at"))
        rows.append(LimitRow(bucket_name, window_label, remaining, resets_at))

    return rows


def fetch_agy() -> list[LimitRow]:
    result = subprocess.run(
        ["agy", "--print", "/usage", "--output-format", "json"],
        capture_output=True,
        text=True,
        timeout=TIMEOUT,
        check=False,
    )
    if result.returncode != 0:
        detail = (result.stderr or result.stdout).strip().splitlines()
        raise RuntimeError(detail[-1] if detail else f"agy exited with status {result.returncode}")

    payload = json.loads(result.stdout)
    status = payload.get("status")
    if status != "SUCCESS":
        raise RuntimeError(payload.get("response") or f"agy status: {status}")

    groups = ((payload.get("command") or {}).get("data") or {}).get("groups") or []
    window_order = {"5h": 0, "weekly": 1}
    window_labels = {"5h": "Five Hour", "weekly": "Weekly"}

    rows: list[LimitRow] = []
    for group in groups:
        group_name = group.get("name") or "agy"
        buckets = sorted(
            group.get("buckets") or [],
            key=lambda b: window_order.get(b.get("window"), 99),
        )
        for bucket in buckets:
            window_key = bucket.get("window")
            window_label = window_labels.get(window_key, bucket.get("name") or "Unknown")
            fraction = bucket.get("remaining_fraction")
            remaining = (
                max(0, min(100, round(float(fraction) * 100)))
                if fraction is not None
                else None
            )
            resets_at = parse_iso_utc(bucket.get("reset_time"))
            rows.append(LimitRow(group_name, window_label, remaining, resets_at))

    return rows


PROVIDERS = {
    "codex": ("Codex", fetch_codex),
    "claude": ("Claude", fetch_claude),
    "agy": ("Antigravity", fetch_agy),
}
ALIASES = {"antigravity": "agy"}


def main(argv: list[str]) -> int:
    if any(arg in ("-h", "--help") for arg in argv):
        print("Usage: usage [codex|claude|agy ...]")
        return 0

    if argv:
        selected: list[str] = []
        for arg in argv:
            key = ALIASES.get(arg.lower(), arg.lower())
            if key not in PROVIDERS:
                print(
                    f"usage: unknown provider: {arg} (expected: codex, claude, agy)",
                    file=sys.stderr,
                )
                return 2
            if key not in selected:
                selected.append(key)
    else:
        selected = list(PROVIDERS)

    results: dict[str, list[LimitRow]] = {}
    errors: dict[str, str] = {}

    with concurrent.futures.ThreadPoolExecutor(max_workers=len(selected)) as pool:
        futures = {
            pool.submit(PROVIDERS[key][1]): key
            for key in selected
        }
        for future in concurrent.futures.as_completed(futures):
            key = futures[future]
            try:
                results[key] = future.result()
            except FileNotFoundError:
                errors[key] = f"{key} command not found"
            except Exception as error:
                errors[key] = str(error)

    all_rows = [row for key in selected for row in results.get(key, [])]
    bucket_width = max((len(row.bucket) for row in all_rows), default=6)
    window_width = max((len(row.window) for row in all_rows), default=9)
    now = datetime.now(BERLIN)

    for idx, key in enumerate(selected):
        if idx > 0:
            print()
        print(style("1;36", PROVIDERS[key][0]))
        if key in errors:
            err_msg = style("31", f"error: {errors[key]}")
            print(f"  {err_msg}")
            continue
        rows = results.get(key, [])
        if not rows:
            empty_msg = style("2", "no quota limits reported")
            print(f"  {empty_msg}")
            continue
        for row in rows:
            print(
                f"  {row.bucket:<{bucket_width}}  "
                f"{row.window:<{window_width}}  "
                f"{format_remaining(row.remaining)}  "
                f"{format_reset(row.resets_at, now)}"
            )

    return 1 if errors else 0


raise SystemExit(main(sys.argv[1:]))
' $argv
end
