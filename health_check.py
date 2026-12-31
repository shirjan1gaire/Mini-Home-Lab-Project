import csv
import subprocess
from datetime import datetime, timezone
from pathlib import Path

import psutil

LOG = Path(__file__).resolve().with_name("health_log.csv")
UNITS = {"nginx": "nginx", "ssh": "ssh", "samba": "smbd", "glances": "glances-web"}


def check_service(unit):
    try:
        result = subprocess.run(
            ["systemctl", "is-active", unit],
            capture_output=True, text=True, timeout=10
        )
    except (OSError, subprocess.TimeoutExpired):
        # Keep the rest of the sample if one check fails.
        return "unknown"
    return result.stdout.strip() or "unknown"


def main():
    timestamp = datetime.now(timezone.utc).isoformat(timespec="seconds")
    cpu = psutil.cpu_percent(interval=1)
    memory = psutil.virtual_memory().percent
    disk = psutil.disk_usage("/").percent
    services = {name: check_service(unit) for name, unit in UNITS.items()}

    print(timestamp)
    print(f"CPU {cpu}% | Memory {memory}% | Disk {disk}%")
    for name, status in services.items():
        print(f"{name}: {status}")

    warnings = []
    if cpu >= 85:
        warnings.append("High CPU usage")
    if memory >= 85:
        warnings.append("High memory usage")
    if disk >= 80:
        warnings.append("Low disk space")
    for name, status in services.items():
        if status != "active":
            warnings.append(f"{name} is {status}")

    for warning in warnings:
        print(f"WARNING: {warning}")
    if not warnings:
        print("All checks passed")

    with LOG.open("a", newline="") as file:
        writer = csv.writer(file)
        if file.tell() == 0:
            writer.writerow(["timestamp", "cpu_percent", "memory_percent", "disk_percent", *services])
        writer.writerow([timestamp, cpu, memory, disk, *services.values()])


if __name__ == "__main__":
    main()
