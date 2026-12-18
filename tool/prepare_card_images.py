#!/usr/bin/env python3
"""Download all 100 Locardo card illustrations and key out the white paper.

Source: https://limitlessdreams.cz/cesko_spolu/img/{id}.webp (including 16 and 98).
Output: assets/cards/cNNN.webp — forest ink (#35483C) on a transparent background,
resized to 512 px wide so the web bundle stays small and cards stay sharp at 2x.

Also fills obrazek_url for cards 16 and 98 in karetni_vyslap_karty.json.
"""

from __future__ import annotations

import io
import json
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
CARDS = ROOT / "assets" / "cards"
JSON_PATH = ROOT / "karetni_vyslap_karty.json"
TARGET_WIDTH = 512
FOREST = np.array([0x35, 0x48, 0x3C], dtype=np.uint8)
# Near-white paper becomes fully transparent; darker ink keeps alpha.
WHITE_CUTOFF = 248.0


def fetch(card_id: int) -> bytes:
    url = f"https://limitlessdreams.cz/cesko_spolu/img/{card_id}.webp"
    request = urllib.request.Request(url, headers={"User-Agent": "locardo-assets"})
    with urllib.request.urlopen(request, timeout=60) as response:
        if response.status != 200:
            raise RuntimeError(f"HTTP {response.status} for {url}")
        return response.read()


def key_ink(raw: bytes) -> Image.Image:
    image = Image.open(io.BytesIO(raw)).convert("RGBA")
    width, height = image.size
    if width != TARGET_WIDTH:
        scaled_height = max(1, round(height * TARGET_WIDTH / width))
        image = image.resize((TARGET_WIDTH, scaled_height), Image.Resampling.LANCZOS)
    pixels = np.asarray(image).astype(np.float32)
    luminance = (
        0.2126 * pixels[:, :, 0]
        + 0.7152 * pixels[:, :, 1]
        + 0.0722 * pixels[:, :, 2]
    )
    # alpha = 255 − luminance, with a hard cutoff so the paper rectangle disappears
    # while grey anti-aliasing stays semi-transparent.
    alpha = np.clip(255.0 - luminance, 0.0, 255.0)
    alpha = np.where(luminance >= WHITE_CUTOFF, 0.0, alpha)
    alpha = np.where(alpha < 6.0, 0.0, alpha)
    output = np.zeros_like(pixels, dtype=np.uint8)
    output[:, :, 0] = FOREST[0]
    output[:, :, 1] = FOREST[1]
    output[:, :, 2] = FOREST[2]
    output[:, :, 3] = alpha.astype(np.uint8)
    return Image.fromarray(output, "RGBA")


def process_one(card_id: int) -> tuple[int, int, int]:
    destination = CARDS / f"c{card_id:03d}.webp"
    if destination.exists() and destination.stat().st_size > 0:
        image = Image.open(destination)
        alpha = image.getchannel("A").getextrema()
        print(f"= {card_id:3d}  already present ({destination.stat().st_size / 1024:.1f} KB)")
        return card_id, destination.stat().st_size, int(alpha[0])

    keyed = key_ink(fetch(card_id))
    destination = CARDS / f"c{card_id:03d}.webp"
    keyed.save(destination, "WEBP", quality=78, method=6)
    alpha = np.asarray(keyed)[:, :, 3]
    return card_id, destination.stat().st_size, int(alpha.min())


def fill_missing_urls() -> None:
    text = JSON_PATH.read_text(encoding="utf-8")
    parts = text.split('"obrazek_url": null')
    if len(parts) == 1:
        data = json.loads(text)
        by_id = {card["id"]: card for card in data["karty"]}
        for card_id in (16, 98):
            expected = f"https://limitlessdreams.cz/cesko_spolu/img/{card_id}.webp"
            if by_id[card_id]["obrazek_url"] != expected:
                raise SystemExit(f"Card {card_id} obrazek_url is {by_id[card_id]['obrazek_url']!r}.")
        print("obrazek_url for cards 16 and 98 already set.")
        return
    if len(parts) != 3:
        raise SystemExit(
            f"Expected exactly two null obrazek_url values, found {len(parts) - 1}."
        )
    # File order is id 16, then id 98.
    updated = (
        parts[0]
        + '"obrazek_url": "https://limitlessdreams.cz/cesko_spolu/img/16.webp"'
        + parts[1]
        + '"obrazek_url": "https://limitlessdreams.cz/cesko_spolu/img/98.webp"'
        + parts[2]
    )
    data = json.loads(updated)
    by_id = {card["id"]: card for card in data["karty"]}
    for card_id in (16, 98):
        expected = f"https://limitlessdreams.cz/cesko_spolu/img/{card_id}.webp"
        if by_id[card_id]["obrazek_url"] != expected:
            raise SystemExit(f"Card {card_id} URL was not updated correctly.")
    JSON_PATH.write_text(updated, encoding="utf-8")
    print("Updated obrazek_url for cards 16 and 98.")


def main() -> None:
    CARDS.mkdir(parents=True, exist_ok=True)
    fill_missing_urls()
    failures: list[str] = []
    sizes: list[int] = []
    with ThreadPoolExecutor(max_workers=8) as pool:
        futures = {pool.submit(process_one, card_id): card_id for card_id in range(1, 101)}
        for future in as_completed(futures):
            card_id = futures[future]
            try:
                _, size, alpha_min = future.result()
            except Exception as error:  # noqa: BLE001 — report and continue
                failures.append(f"{card_id}: {error}")
                print(f"✗ {card_id}: {error}", file=sys.stderr)
                continue
            sizes.append(size)
            if alpha_min != 0:
                failures.append(f"{card_id}: alpha min is {alpha_min}, expected 0")
            print(f"✓ {card_id:3d}  {size / 1024:6.1f} KB  alpha_min={alpha_min}")
    count = len(list(CARDS.glob("c*.webp")))
    total = sum(sizes)
    print(
        f"\nWrote {count} images, {total / 1024 / 1024:.2f} MB"
        + (f", {len(failures)} problems" if failures else "")
    )
    if failures or count != 100:
        for failure in failures:
            print(failure, file=sys.stderr)
        raise SystemExit(1)


if __name__ == "__main__":
    main()
