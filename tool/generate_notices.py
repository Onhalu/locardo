#!/usr/bin/env python3
"""Write web/NOTICES.txt from the Flutter SDK and pubspec.lock packages."""

from __future__ import annotations

import os
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "pubspec.lock"
OUT = ROOT / "web" / "NOTICES.txt"

LICENSE_NAMES = (
    "LICENSE",
    "LICENSE.txt",
    "LICENSE.md",
    "COPYING",
    "COPYING.txt",
    "NOTICE",
    "NOTICE.txt",
)


def flutter_root() -> Path:
    env = os.environ.get("FLUTTER_ROOT")
    if env:
        return Path(env)
    which = Path("/opt/flutter")
    if (which / "LICENSE").exists():
        return which
    raise SystemExit("Flutter SDK LICENSE not found; set FLUTTER_ROOT")


def pub_cache() -> Path:
    env = os.environ.get("PUB_CACHE")
    if env:
        return Path(env)
    return Path.home() / ".pub-cache"


def parse_lock() -> list[tuple[str, str, str]]:
    packages: list[tuple[str, str, str]] = []
    name = version = source = None
    hosted_name = None
    for line in LOCK.read_text().splitlines():
        if re.match(r"^  [A-Za-z0-9_]+:$", line):
            if name and version:
                packages.append((hosted_name or name, version, source or "hosted"))
            name = line.strip()[:-1]
            version = source = hosted_name = None
        elif line.startswith("    version:"):
            version = line.split(":", 1)[1].strip().strip('"')
        elif line.startswith("    source:"):
            source = line.split(":", 1)[1].strip()
        elif line.startswith("      name:"):
            hosted_name = line.split(":", 1)[1].strip()
    if name and version:
        packages.append((hosted_name or name, version, source or "hosted"))
    return packages


def find_license_files(directory: Path) -> list[Path]:
    found: list[Path] = []
    if not directory.is_dir():
        return found
    for name in LICENSE_NAMES:
        path = directory / name
        if path.is_file():
            found.append(path)
    return found


def package_dir(cache: Path, name: str, version: str, source: str) -> Path | None:
    if source == "sdk":
        sdk_pkg = flutter_root() / "packages" / name
        return sdk_pkg if sdk_pkg.is_dir() else None
    hosted = cache / "hosted" / "pub.dev" / f"{name}-{version}"
    if hosted.is_dir():
        return hosted
    # Older cache layouts
    for candidate in cache.glob(f"**/{name}-{version}"):
        if candidate.is_dir():
            return candidate
    return None


def section(title: str, body: str) -> str:
    bar = "=" * 72
    return f"{bar}\n{title}\n{bar}\n\n{body.strip()}\n"


def main() -> None:
    chunks = [
        "Locardo — third-party software notices",
        "",
        "This file collects the copyright and license notices for Flutter and the",
        "Dart/Flutter packages used to build the Locardo web app. The application",
        "itself is not covered by these third-party licenses.",
        "",
    ]

    sdk_license = flutter_root() / "LICENSE"
    chunks.append(section("Flutter SDK", sdk_license.read_text(errors="replace")))

    cache = pub_cache()
    missing: list[str] = []
    for name, version, source in parse_lock():
        directory = package_dir(cache, name, version, source)
        files = find_license_files(directory) if directory else []
        title = f"{name} {version}"
        if not files and source == "sdk":
            chunks.append(
                section(
                    title,
                    "This Flutter SDK package is covered by the Flutter SDK license above.",
                )
            )
            continue
        if not files:
            missing.append(title)
            chunks.append(
                section(
                    title,
                    "License text was not found in the local package cache.",
                )
            )
            continue
        body = "\n\n".join(
            f"--- {path.name} ---\n{path.read_text(errors='replace').strip()}"
            for path in files
        )
        chunks.append(section(title, body))

    OUT.write_text("\n".join(chunks).rstrip() + "\n")
    print(f"Wrote {OUT} ({OUT.stat().st_size} bytes)")
    if missing:
        print("Missing license files:")
        for item in missing:
            print(f"  - {item}")


if __name__ == "__main__":
    main()
