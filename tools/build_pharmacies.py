"""Build assets/data/pharmacies.json (36 pharmacies, 4 per Bali region) from tools/osm_bali_raw.json."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW_PATH = Path(__file__).resolve().parent / "osm_bali_raw.json"
OUT_PATH = ROOT / "assets" / "data" / "pharmacies.json"

# Curated selection using real OSM coordinates (from osm_bali_raw.json) where available,
# plus synthetic town-center points where OSM lacks coverage (Bangli town & Jembrana).
CURATED = [
    # --- Denpasar (4) ---
    {
        "region": "Denpasar",
        "lat": -8.6774848,
        "lng": 115.2586649,
        "address": "Jl. Danau Tamblingan No. 12, Sanur",
        "phone": "+62361000101",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    {
        "region": "Denpasar",
        "lat": -8.6513455,
        "lng": 115.2171704,
        "address": "Jl. Veteran No. 18, Denpasar",
        "phone": "+62361000102",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": False,
    },
    {
        "region": "Denpasar",
        "lat": -8.6791446,
        "lng": 115.2583625,
        "address": "Jl. Bypass Ngurah Rai No. 45, Sanur",
        "phone": "+62361000103",
        "hours": {"is24h": False, "open": "18:00", "close": "02:00"},
        "isSynthetic": False,
    },
    {
        "region": "Denpasar",
        "lat": -8.6490061,
        "lng": 115.2208278,
        "address": "Jl. Pattimura No. 27, Denpasar",
        "phone": "+62361000104",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    # --- Badung (4: Mangupura, Kuta, Nusa Dua, Canggu) ---
    {
        "region": "Badung",
        "lat": -8.5501155,
        "lng": 115.1702,
        "address": "Jl. Raya Mengwi No. 14, Mangupura",
        "phone": "+62361000105",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    {
        "region": "Badung",
        "lat": -8.7219544,
        "lng": 115.178503,
        "address": "Jl. Raya Kuta No. 88, Badung",
        "phone": "+62361000106",
        "hours": {"is24h": False, "open": "18:00", "close": "02:00"},
        "isSynthetic": False,
    },
    {
        "region": "Badung",
        "lat": -8.7987744,
        "lng": 115.222679,
        "address": "Jl. Bypass Ngurah Rai No. 102, Nusa Dua",
        "phone": "+62361000107",
        "hours": {"is24h": False, "open": "09:00", "close": "23:00"},
        "isSynthetic": False,
    },
    {
        "region": "Badung",
        "lat": -8.6406807,
        "lng": 115.1433887,
        "address": "Jl. Pantai Batu Bolong No. 32, Canggu",
        "phone": "+62361000108",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    # --- Gianyar (4: Ubud & Gianyar kota) ---
    {
        "region": "Gianyar",
        "lat": -8.5079947,
        "lng": 115.2650887,
        "address": "Jl. Raya Ubud No. 19, Gianyar",
        "phone": "+62361000109",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    {
        "region": "Gianyar",
        "lat": -8.5087591,
        "lng": 115.2680467,
        "address": "Jl. Monkey Forest No. 41, Ubud",
        "phone": "+62361000110",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": False,
    },
    {
        "region": "Gianyar",
        "lat": -8.5373042,
        "lng": 115.3230656,
        "address": "Jl. Ciung Wanara No. 9, Gianyar",
        "phone": "+62361000111",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    {
        "region": "Gianyar",
        "lat": -8.5412848,
        "lng": 115.3267116,
        "address": "Jl. I Gusti Ngurah Rai No. 52, Gianyar",
        "phone": "+62361000112",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": False,
    },
    # --- Tabanan (4) ---
    {
        "region": "Tabanan",
        "lat": -8.5403239,
        "lng": 115.1263976,
        "address": "Jl. Pahlawan No. 11, Tabanan",
        "phone": "+62361000113",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    {
        "region": "Tabanan",
        "lat": -8.5329494,
        "lng": 115.1273445,
        "address": "Jl. Dr. Ir. Soekarno No. 30, Tabanan",
        "phone": "+62361000114",
        "hours": {"is24h": False, "open": "08:00", "close": "21:00"},
        "isSynthetic": False,
    },
    {
        "region": "Tabanan",
        "lat": -8.4714268,
        "lng": 115.1370883,
        "address": "Jl. Raya Penebel No. 7, Tabanan",
        "phone": "+62361000115",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": False,
    },
    {
        "region": "Tabanan",
        "lat": -8.4286565,
        "lng": 115.144168,
        "address": "Jl. Raya Marga No. 25, Tabanan",
        "phone": "+62361000116",
        "hours": {"is24h": False, "open": "17:00", "close": "02:00"},
        "isSynthetic": False,
    },
    # --- Klungkung (4) ---
    {
        "region": "Klungkung",
        "lat": -8.5384744,
        "lng": 115.3953434,
        "address": "Jl. Puputan No. 16, Semarapura",
        "phone": "+62366000117",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    {
        "region": "Klungkung",
        "lat": -8.5411046,
        "lng": 115.3948518,
        "address": "Jl. Untung Surapati No. 22, Semarapura",
        "phone": "+62366000118",
        "hours": {"is24h": False, "open": "08:00", "close": "21:00"},
        "isSynthetic": False,
    },
    {
        "region": "Klungkung",
        "lat": -8.567846,
        "lng": 115.3847932,
        "address": "Jl. Raya Lepan No. 8, Klungkung",
        "phone": "+62366000119",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": False,
    },
    {
        "region": "Klungkung",
        "lat": -8.6739482,
        "lng": 115.5590844,
        "address": "Jl. Raya Sampalan No. 5, Klungkung",
        "phone": "+62366000120",
        "hours": {"is24h": False, "open": "07:00", "close": "20:00"},
        "isSynthetic": False,
    },
    # --- Bangli (4: 1 OSM Kintamani + 3 synthetic near Bangli area/town) ---
    {
        "region": "Bangli",
        "lat": -8.3347,
        "lng": 115.3441,
        "address": "Jl. Nusantara No. 10, Bangli",
        "phone": "+62366000121",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": True,
    },
    {
        "region": "Bangli",
        "lat": -8.3395,
        "lng": 115.3492,
        "address": "Jl. Kusumayudha No. 24, Bangli",
        "phone": "+62366000122",
        "hours": {"is24h": False, "open": "08:00", "close": "21:00"},
        "isSynthetic": True,
    },
    {
        "region": "Bangli",
        "lat": -8.4540,
        "lng": 115.3550,
        "address": "Jl. Brigjen Ngurah Rai No. 33, Bangli",
        "phone": "+62366000123",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": True,
    },
    {
        "region": "Bangli",
        "lat": -8.1246721,
        "lng": 115.3383676,
        "address": "Jl. Raya Penelokan No. 15, Bangli",
        "phone": "+62366000124",
        "hours": {"is24h": False, "open": "08:00", "close": "20:00"},
        "isSynthetic": False,
    },
    # --- Karangasem (4) ---
    {
        "region": "Karangasem",
        "lat": -8.4481358,
        "lng": 115.6162125,
        "address": "Jl. Gajah Mada No. 21, Amlapura",
        "phone": "+62363000125",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    {
        "region": "Karangasem",
        "lat": -8.4496489,
        "lng": 115.6065837,
        "address": "Jl. Panglima Besar Sudirman No. 40, Amlapura",
        "phone": "+62363000126",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": False,
    },
    {
        "region": "Karangasem",
        "lat": -8.4364688,
        "lng": 115.6121111,
        "address": "Jl. Ngurah Rai No. 18, Karangasem",
        "phone": "+62363000127",
        "hours": {"is24h": False, "open": "08:00", "close": "21:00"},
        "isSynthetic": False,
    },
    {
        "region": "Karangasem",
        "lat": -8.3446475,
        "lng": 115.6143925,
        "address": "Jl. Raya Abang No. 6, Karangasem",
        "phone": "+62363000128",
        "hours": {"is24h": False, "open": "07:00", "close": "20:00"},
        "isSynthetic": False,
    },
    # --- Buleleng (4) ---
    {
        "region": "Buleleng",
        "lat": -8.119896,
        "lng": 115.0921573,
        "address": "Jl. Ahmad Yani No. 35, Singaraja",
        "phone": "+62362000129",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": False,
    },
    {
        "region": "Buleleng",
        "lat": -8.1249344,
        "lng": 115.0685194,
        "address": "Jl. Sudirman No. 48, Singaraja",
        "phone": "+62362000130",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": False,
    },
    {
        "region": "Buleleng",
        "lat": -8.1566975,
        "lng": 115.0432813,
        "address": "Jl. Raya Lovina No. 17, Buleleng",
        "phone": "+62362000131",
        "hours": {"is24h": False, "open": "08:00", "close": "21:00"},
        "isSynthetic": False,
    },
    {
        "region": "Buleleng",
        "lat": -8.1963072,
        "lng": 114.9346188,
        "address": "Jl. Seririt-Singaraja No. 60, Buleleng",
        "phone": "+62362000132",
        "hours": {"is24h": False, "open": "18:00", "close": "02:00"},
        "isSynthetic": False,
    },
    # --- Jembrana (4 synthetic around Negara) ---
    {
        "region": "Jembrana",
        "lat": -8.3569,
        "lng": 114.6169,
        "address": "Jl. Ngurah Rai No. 22, Negara",
        "phone": "+62365000133",
        "hours": {"is24h": True, "open": None, "close": None},
        "isSynthetic": True,
    },
    {
        "region": "Jembrana",
        "lat": -8.3598,
        "lng": 114.6245,
        "address": "Jl. Udayana No. 14, Negara",
        "phone": "+62365000134",
        "hours": {"is24h": False, "open": "08:00", "close": "22:00"},
        "isSynthetic": True,
    },
    {
        "region": "Jembrana",
        "lat": -8.3512,
        "lng": 114.6075,
        "address": "Jl. Jend. Sudirman No. 31, Negara",
        "phone": "+62365000135",
        "hours": {"is24h": False, "open": "08:00", "close": "21:00"},
        "isSynthetic": True,
    },
    {
        "region": "Jembrana",
        "lat": -8.3680,
        "lng": 114.6420,
        "address": "Jl. Denpasar-Gilimanuk No. 50, Jembrana",
        "phone": "+62365000136",
        "hours": {"is24h": False, "open": "07:00", "close": "20:00"},
        "isSynthetic": True,
    },
]


def main() -> None:
    if not RAW_PATH.exists():
        raise FileNotFoundError(f"Missing raw Overpass snapshot: {RAW_PATH}")

    raw_elements = json.loads(RAW_PATH.read_text(encoding="utf-8")).get("elements", [])
    raw_coords = set()
    for elem in raw_elements:
        lat = elem.get("lat") or (elem.get("center") or {}).get("lat")
        lng = elem.get("lon") or (elem.get("center") or {}).get("lon")
        if lat is not None and lng is not None:
            raw_coords.add((round(float(lat), 7), round(float(lng), 7)))

    pharmacies = []
    for index, item in enumerate(CURATED, start=1):
        coord_key = (round(item["lat"], 7), round(item["lng"], 7))
        if not item["isSynthetic"] and coord_key not in raw_coords:
            raise ValueError(f"Non-synthetic coord not found in raw OSM snapshot: {coord_key}")
        pharmacies.append(
            {
                "id": f"ph{index:02d}",
                "name": f"Apotek Sehat {index}",
                "address": item["address"],
                "phone": item["phone"],
                "lat": item["lat"],
                "lng": item["lng"],
                "hours": item["hours"],
                "region": item["region"],
                "isSynthetic": item["isSynthetic"],
            }
        )

    OUT_PATH.write_text(
        json.dumps(pharmacies, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(f"Wrote {len(pharmacies)} pharmacies to {OUT_PATH}")


if __name__ == "__main__":
    main()
