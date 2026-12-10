#!/usr/bin/env python3
import time
import json
import os
import subprocess
import logging
from pathlib import Path
from datetime import datetime
from logging.handlers import RotatingFileHandler

INTERVAL = 5

logger = logging.getLogger("freeze-monitor")
logger.setLevel(logging.INFO)

handler = RotatingFileHandler(
    "/var/log/freeze-monitor/history.jsonl",
    maxBytes=5 * 1024 * 1024,
    backupCount=9
)
logger.addHandler(handler)


def read(path):
    try:
        return Path(path).read_text().strip()
    except OSError:
        return ""


def command(args):
    try:
        return subprocess.check_output(
            args,
            text=True,
            stderr=subprocess.DEVNULL,
            timeout=3
        ).strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def gpu():
    for device in Path("/sys/bus/pci/devices").glob("*"):
        if read(device / "vendor") != "0x10de":
            continue

        if not read(device / "class").startswith("0x03"):
            continue

        state = read(device / "power/runtime_status")

        if state != "active":
            return {"state": state}

        return {
            "state": state,
            "metrics": command([
                "nvidia-smi",
                "--query-gpu=temperature.gpu,"
                "utilization.gpu,memory.used,"
                "memory.total,power.draw",
                "--format=csv,noheader,nounits"
            ])
        }

    return {}


def temperatures():
    result = {}

    for device in Path("/sys/class/hwmon").glob("hwmon*"):
        name = read(device / "name")

        if name != "coretemp":
            continue

        for sensor in device.glob("temp*_input"):
            value = read(sensor)
            if value:
                result[sensor.name] = int(value) / 1000

    return result


counter = 0

while True:
    started = time.monotonic()

    try:
        data = {
            "time": datetime.now().astimezone().isoformat(),
            "boot_id": read("/proc/sys/kernel/random/boot_id"),
            "load": os.getloadavg(),
            "memory": read("/proc/meminfo"),
            "swap": read("/proc/swaps"),
            "zram": read("/sys/block/zram0/mm_stat"),
            "vmstat": read("/proc/vmstat"),
            "cpu": read("/proc/stat"),
            "disk": read("/proc/diskstats"),
            "pressure": {
                key: read("/proc/pressure/" + key)
                for key in ["memory", "cpu", "io"]
            },
            "temperatures": temperatures()
        }

        if counter % 3 == 0:
            data["gpu"] = gpu()

            data["top_memory"] = command([
                "ps", "-eo", "pid,comm,pcpu,pmem,rss",
                "--sort=-rss"
            ]).splitlines()[:11]

            data["top_cpu"] = command([
                "ps", "-eo", "pid,comm,pcpu,pmem,rss",
                "--sort=-pcpu"
            ]).splitlines()[:11]

        logger.info(json.dumps(data, ensure_ascii=False))

        if counter % 6 == 0:
            handler.flush()
            os.fsync(handler.stream.fileno())

    except Exception as error:
        logger.error(json.dumps({
            "time": datetime.now().isoformat(),
            "error": str(error)
        }))

    counter += 1
    time.sleep(max(0.1, INTERVAL - (time.monotonic() - started)))
