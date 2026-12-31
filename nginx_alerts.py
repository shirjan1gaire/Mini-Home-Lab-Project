import json
import subprocess
import time
from pathlib import Path
from urllib.request import Request, urlopen

WEBHOOK = (Path.home() / ".config/homelab/discord_webhook").read_text().strip()


def healthy(recovering):
    result = subprocess.run(["systemctl", "is-active", "nginx.service"],
                            capture_output=True, text=True, timeout=4)
    if result.stdout.strip() != "active":
        return False
    # Wait for a working homepage before reporting recovery.
    if recovering:
        try:
            with urlopen("http://127.0.0.1/", timeout=2) as page:
                return page.status == 200
        except OSError:
            return False
    return True


def notify(down):
    title = "🔴 Nginx unavailable" if down else "🟢 Nginx recovered"
    detail = "Service is not active." if down else "Service active. Homepage returned HTTP 200."
    body = {"embeds": [{"title": title, "description": "LAB-SRV-01 | " + detail,
                        "color": 14423100 if down else 3066993}]}
    request = Request(WEBHOOK + "?wait=true", data=json.dumps(body).encode(),
                      headers={"Content-Type": "application/json", "User-Agent": "HomeLabMonitor/1.0"})
    with urlopen(request, timeout=5) as response:
        print(title, response.status, flush=True)


def monitor():
    down = False
    # Keep alerts in order if Discord is unreachable.
    pending = []
    retry_at = 0
    while True:
        try:
            current = not healthy(down)
        except (OSError, subprocess.TimeoutExpired):
            print("Service check failed", flush=True)
        else:
            if current != down:
                down = current
                pending.append(down)
        if pending and time.monotonic() >= retry_at:
            try:
                notify(pending[0])
            except (OSError, ValueError) as error:
                print("Discord delivery failed", getattr(error, "code", ""), flush=True)
                retry_at = time.monotonic() + 30
            else:
                pending.pop(0)
        time.sleep(1)


if __name__ == "__main__":
    monitor()
