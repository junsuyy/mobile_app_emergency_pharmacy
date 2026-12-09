"""Build deterministic assets/data/stock.json aligned with 36 pharmacies (D1) and 15 medicines (D2)."""

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PHARMACIES_PATH = ROOT / "assets" / "data" / "pharmacies.json"
MEDICINES_PATH = ROOT / "assets" / "data" / "medicines.json"
OUT_PATH = ROOT / "assets" / "data" / "stock.json"

SANUR_DEMO = (-8.6750, 115.2611)


def haversine_km(a: tuple[float, float], b: tuple[float, float]) -> float:
    r = 6371.0
    lat1, lng1 = math.radians(a[0]), math.radians(a[1])
    lat2, lng2 = math.radians(b[0]), math.radians(b[1])
    dlat = lat2 - lat1
    dlng = lng2 - lng1
    h = math.sin(dlat / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin(dlng / 2) ** 2
    return 2 * r * math.asin(math.sqrt(h))


def is_open_at_0100(hours: dict) -> bool:
    if hours["is24h"]:
        return True
    open_m = int(hours["open"][:2]) * 60 + int(hours["open"][3:])
    close_m = int(hours["close"][:2]) * 60 + int(hours["close"][3:])
    target = 60  # 01:00
    if open_m < close_m:
        return open_m <= target < close_m
    return target >= open_m or target < close_m


def main() -> None:
    pharmacies = json.loads(PHARMACIES_PATH.read_text(encoding="utf-8"))
    medicines = json.loads(MEDICINES_PATH.read_text(encoding="utf-8"))
    valid_ph = {p["id"] for p in pharmacies}
    valid_md = {m["id"] for m in medicines}

    # Preserve first two rows expected by data_test.dart and Scenarios A & B.
    entries = [
        {"pharmacyId": "ph01", "medicineId": "md01", "quantity": 12, "updatedMinutesAgo": 15},
        {"pharmacyId": "ph02", "medicineId": "md01", "quantity": 3, "updatedMinutesAgo": 1500},
        # Scenario B at Sanur: ph01 out of Panadol (md02), ph03 (open 18-02) has Panadol.
        {"pharmacyId": "ph01", "medicineId": "md02", "quantity": 0, "updatedMinutesAgo": 30},
        {"pharmacyId": "ph03", "medicineId": "md02", "quantity": 10, "updatedMinutesAgo": 20},
        # Scenario C at Sanur: Biogesic (md11) out of stock across Sanur/Denpasar within 5 km.
        {"pharmacyId": "ph01", "medicineId": "md11", "quantity": 0, "updatedMinutesAgo": 25},
        {"pharmacyId": "ph03", "medicineId": "md11", "quantity": 0, "updatedMinutesAgo": 40},
        # Limited stock & stale examples.
        {"pharmacyId": "ph01", "medicineId": "md03", "quantity": 4, "updatedMinutesAgo": 60},
        {"pharmacyId": "ph02", "medicineId": "md04", "quantity": 8, "updatedMinutesAgo": 45},
        {"pharmacyId": "ph01", "medicineId": "md12", "quantity": 0, "updatedMinutesAgo": 50},
    ]
    seen = {(e["pharmacyId"], e["medicineId"]) for e in entries}

    def add(ph_id: str, md_id: str, qty: int, mins: int) -> None:
        if ph_id not in valid_ph or md_id not in valid_md:
            raise ValueError(f"Invalid reference: {ph_id}, {md_id}")
        if (ph_id, md_id) in seen:
            return
        seen.add((ph_id, md_id))
        entries.append(
            {
                "pharmacyId": ph_id,
                "medicineId": md_id,
                "quantity": qty,
                "updatedMinutesAgo": mins,
            }
        )

    popular_other_ids = ["md03", "md05", "md06", "md07", "md08", "md09", "md10"]
    extra_brand_ids = ["md13", "md14", "md04", "md12", "md15"]

    for idx, ph in enumerate(pharmacies):
        ph_id = ph["id"]
        dist_sanur = haversine_km(SANUR_DEMO, (ph["lat"], ph["lng"]))
        open_0100 = is_open_at_0100(ph["hours"])

        # Every pharmacy open at 01:00 stocks Sanmol (Paracetamol) as Tersedia (>= 6).
        if open_0100:
            add(ph_id, "md01", 10 + (idx % 6), 15 + (idx * 5) % 90)
            # Some 01:00-open pharmacies outside ph01 also stock Panadol (md02).
            if idx % 2 == 0:
                add(ph_id, "md02", 8 + (idx % 5), 25 + (idx * 7) % 120)
        else:
            # Closed pharmacies carry varied stock (some 0, some limited, some stale).
            qty = 0 if idx % 4 == 0 else (3 if idx % 3 == 0 else 9)
            mins = 1600 if idx % 5 == 0 else 40 + (idx * 9) % 180
            add(ph_id, "md01", qty, mins)

        # Ensure Scenario C: md11 (Biogesic) is 0 within 10 km of Sanur, stocked further away.
        if dist_sanur <= 10.0:
            add(ph_id, "md11", 0, 35)
        elif idx % 4 == 1:
            add(ph_id, "md11", 7, 120)

        # Distribute popular OTC medicines across pharmacies.
        for offset in range(3):
            md_id = popular_other_ids[(idx + offset) % len(popular_other_ids)]
            qty = 0 if (idx + offset) % 7 == 0 else (4 if (idx + offset) % 5 == 0 else 11)
            mins = 1750 if (idx + offset) % 11 == 0 else 20 + ((idx + offset) * 11) % 300
            add(ph_id, md_id, qty, mins)

        # Distribute extra brands & prescription items selectively.
        extra_md = extra_brand_ids[idx % len(extra_brand_ids)]
        extra_qty = 4 if extra_md in ("md13", "md14") else 7
        if dist_sanur <= 5.0 and extra_md == "md12":
            extra_qty = 0
        add(ph_id, extra_md, extra_qty, 90 + (idx * 13) % 240)

    OUT_PATH.write_text(
        json.dumps(entries, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(f"Wrote {len(entries)} stock entries to {OUT_PATH}")


if __name__ == "__main__":
    main()
