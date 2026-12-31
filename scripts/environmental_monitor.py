import csv
import math
import random
from collections import Counter
from datetime import datetime, timedelta, timezone
from pathlib import Path

OUTPUT = Path(__file__).resolve().with_name("environmental_log.csv")
START = datetime(2026, 12, 24, tzinfo=timezone.utc)


def classify(temperature, humidity):
    if temperature >= 30 or humidity >= 70:
        return "CRITICAL"
    if temperature >= 27 or humidity >= 60:
        return "WARNING"
    return "NORMAL"


def main():
    rng = random.Random(42)  # Repeat the same day on each run.
    counts = Counter()
    with OUTPUT.open("w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["timestamp", "temperature_c", "humidity_percent", "status"])

        for minute in range(0, 24 * 60, 5):
            timestamp = START + timedelta(minutes=minute)
            hour = minute / 60
            angle = 2 * math.pi * hour / 24
            temperature = 22 + 1.5 * math.sin(angle) + rng.uniform(-0.4, 0.4)
            humidity = 45 + 3 * math.cos(angle) + rng.uniform(-1, 1)

            # Cooling fails at noon and comes back at 14:00 UTC.
            if 12 <= hour < 14:
                temperature += (hour - 12) * 6
            elif 14 <= hour < 16:
                temperature += (16 - hour) * 6

            # A separate humidity spike peaks at 19:00 UTC.
            if 18 <= hour < 20:
                humidity += 23 * math.sin(math.pi * (hour - 18) / 2)

            temperature = round(temperature, 1)
            humidity = round(humidity, 1)
            status = classify(temperature, humidity)
            counts[status] += 1
            writer.writerow([timestamp.isoformat(), temperature, humidity, status])

    print(f"Saved {sum(counts.values())} simulated readings to {OUTPUT.name}")
    for status in ("NORMAL", "WARNING", "CRITICAL"):
        print(f"{status}: {counts[status]}")


if __name__ == "__main__":
    main()
