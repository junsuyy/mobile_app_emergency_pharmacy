"""One-shot script to fetch amenity=pharmacy within Bali bounding box from Overpass API."""

from pathlib import Path
import urllib.parse
import urllib.request

QUERY = """[out:json][timeout:30];
(
  node["amenity"="pharmacy"](-8.90,114.40,-8.00,115.75);
  way["amenity"="pharmacy"](-8.90,114.40,-8.00,115.75);
);
out center tags;
"""

ENDPOINTS = (
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
    "https://maps.mail.ru/osm/tools/overpass/api/interpreter",
)

OUT_PATH = Path(__file__).resolve().parent / "osm_bali_raw.json"


def main() -> None:
    data = urllib.parse.urlencode({"data": QUERY}).encode("utf-8")
    for url in ENDPOINTS:
        req = urllib.request.Request(
            url,
            data=data,
            headers={"User-Agent": "ApotekDarurat-PBO-Snapshot/1.0"},
        )
        try:
            with urllib.request.urlopen(req, timeout=45) as resp:
                raw = resp.read()
            OUT_PATH.write_bytes(raw)
            print(f"Saved {len(raw)} bytes from {url} to {OUT_PATH}")
            return
        except Exception as exc:
            print(f"Mirror failed ({url}): {exc}")
    raise RuntimeError("All Overpass mirrors failed.")


if __name__ == "__main__":
    main()
