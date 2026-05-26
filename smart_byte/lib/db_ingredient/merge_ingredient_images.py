#!/usr/bin/env python3
"""Merge Unsplash image URLs into ingredient_types.csv (image column).

Curated URLs match the project seed list; query strings normalized to
?auto=format&fit=crop&w=600&q=80

Photo slugs were checked with HTTP GET (expect 200); broken Unsplash IDs
were replaced with working alternatives before regenerating the CSV.
"""
from __future__ import annotations

import csv
from pathlib import Path

HERE = Path(__file__).resolve().parent

Q = "?auto=format&fit=crop&w=600&q=80"

# photo slug per catalog id (1..186)
_PHOTOS: dict[int, str] = {
    1: "photo-1544025162-d76694265947",
    2: "photo-1600891964599-f61ba0e24092",
    3: "photo-1546964124-0cce460f38ef",
    4: "photo-1516467508483-a7212febe31a",
    5: "photo-1568901346375-23c9450c58cd",
    6: "photo-1588166524941-3bf61a9c41db",
    7: "photo-1544025162-d76694265947",
    8: "photo-1516467508483-a7212febe31a",
    9: "photo-1626082927389-6cd097cdc6ec",
    10: "photo-1516467508483-a7212febe31a",
    11: "photo-1588166524941-3bf61a9c41db",
    12: "photo-1604503468506-a8da13d82791",
    13: "photo-1598103442097-8b74394b95c6",
    14: "photo-1567620832903-9fc6debc209f",
    15: "photo-1626082927389-6cd097cdc6ec",
    16: "photo-1604503468506-a8da13d82791",
    17: "photo-1516467508483-a7212febe31a",
    18: "photo-1603048588665-791ca8aea617",
    19: "photo-1551183053-bf91a1d81141",
    20: "photo-1544025162-d76694265947",
    21: "photo-1544025162-d76694265947",
    22: "photo-1541518763669-27fef04b14ea",
    23: "photo-1541518763669-27fef04b14ea",
    24: "photo-1541518763669-27fef04b14ea",
    25: "photo-1568901346375-23c9450c58cd",
    26: "photo-1624462966581-bc6d768cbce5",
    27: "photo-1534422298391-e4f8c172dddb",
    28: "photo-1519708227418-c8fd9a32b7a2",
    29: "photo-1534604973900-c43ab4c2e0ab",
    30: "photo-1534422298391-e4f8c172dddb",
    31: "photo-1534422298391-e4f8c172dddb",
    32: "photo-1534422298391-e4f8c172dddb",
    33: "photo-1534422298391-e4f8c172dddb",
    34: "photo-1534422298391-e4f8c172dddb",
    35: "photo-1534422298391-e4f8c172dddb",
    36: "photo-1545671913-b89ac1b4ac10",
    37: "photo-1599487488170-d11ec9c172f0",
    38: "photo-1565557623262-b51c2513a641",
    39: "photo-1565557623262-b51c2513a641",
    40: "photo-1534422298391-e4f8c172dddb",
    41: "photo-1541544741938-0af808871cc0",
    42: "photo-1560806887-1e4cd0b6cbd6",
    43: "photo-1571771894821-ce9b6c11b08e",
    44: "photo-1547514701-42782101795e",
    45: "photo-1560806887-1e4cd0b6cbd6",
    46: "photo-1537640538966-79f369143f8f",
    47: "photo-1464965911861-746a04b4bca6",
    48: "photo-1571771894821-ce9b6c11b08e",
    49: "photo-1587049352846-4a222e784d38",
    50: "photo-1550258987-190a2d41a8ba",
    51: "photo-1553279768-865429fa0078",
    52: "photo-1585059895524-72359e06133a",
    53: "photo-1553279768-865429fa0078",
    54: "photo-1603052875302-d376b7c0638a",
    55: "photo-1464965911861-746a04b4bca6",
    56: "photo-1464965911861-746a04b4bca6",
    57: "photo-1601004890684-d8cbf643f5f2",
    58: "photo-1523049673857-eb18f1d7b578",
    59: "photo-1590502593747-42a996133562",
    60: "photo-1536256263959-770b48d82b0a",
    61: "photo-1587314168485-3236d6710814",
    62: "photo-1595855759920-86582396756a",
    63: "photo-1595855759920-86582396756a",
    64: "photo-1556801712-76c8eb07bbc9",
    65: "photo-1567306226416-28f0efdc88ce",
    66: "photo-1453227588063-bb302b62f50b",
    67: "photo-1518977676601-b53f82aba655",
    68: "photo-1596040033229-a9821ebd058d",
    69: "photo-1506815444479-bfdb1e96c566",
    70: "photo-1624462966581-bc6d768cbce5",
    71: "photo-1584269600464-37b1b58a9fe7",
    72: "photo-1615485290382-441e4d049cb5",
    73: "photo-1584269600464-37b1b58a9fe7",
    74: "photo-1610970881699-44a5587cabec",
    75: "photo-1453227588063-bb302b62f50b",
    76: "photo-1568584711271-6c929fb49b60",
    77: "photo-1453227588063-bb302b62f50b",
    78: "photo-1576045057995-568f588f82fb",
    79: "photo-1567306226416-28f0efdc88ce",
    80: "photo-1515471209610-dae1c92d8777",
    81: "photo-1534308983496-4fabb1a015ee",
    82: "photo-1444492417251-9c84a5fa18e0",
    83: "photo-1444492417251-9c84a5fa18e0",
    84: "photo-1551754655-cd27e38d2076",
    85: "photo-1506815444479-bfdb1e96c566",
    86: "photo-1615485290382-441e4d049cb5",
    87: "photo-1515471209610-dae1c92d8777",
    88: "photo-1506815444479-bfdb1e96c566",
    89: "photo-1610970881699-44a5587cabec",
    90: "photo-1549931319-a545dcf3bc73",
    91: "photo-1511381939415-e44015466834",
    92: "photo-1511381939415-e44015466834",
    93: "photo-1587132137056-bfbf0166836e",
    94: "photo-1581798459219-318e76aecc7b",
    95: "photo-1578849278619-e73505e9610f",
    96: "photo-1578849278619-e73505e9610f",
    97: "photo-1568254183919-78a4f43a2877",
    98: "photo-1567306226416-28f0efdc88ce",
    99: "photo-1606923829579-0cb981a83e2e",
    100: "photo-1606923829579-0cb981a83e2e",
    101: "photo-1606923829579-0cb981a83e2e",
    102: "photo-1587049352846-4a222e784d38",
    103: "photo-1601004890684-d8cbf643f5f2",
    104: "photo-1488415032361-b7e238421f1b",
    105: "photo-1551632436-cbf8dd35adfa",
    106: "photo-1613478223719-2ab802602423",
    107: "photo-1613478223719-2ab802602423",
    108: "photo-1534308983496-4fabb1a015ee",
    109: "photo-1622483767028-3f66f32aef97",
    110: "photo-1600271886742-f049cd451bba",
    111: "photo-1509042239860-f550ce710b93",
    112: "photo-1514432324607-a09d9b4aefdd",
    113: "photo-1536256263959-770b48d82b0a",
    114: "photo-1544787219-7f47ccb76574",
    115: "photo-1576092768241-dec231879fc3",
    116: "photo-1532634922-8fe0b757fb13",
    117: "photo-1510812431401-41d2bd2722f3",
    118: "photo-1584916201218-f4242ceb4809",
    119: "photo-1510812431401-41d2bd2722f3",
    120: "photo-1622483767028-3f66f32aef97",
    121: "photo-1474979266404-7eaacbcd87c5",
    122: "photo-1474979266404-7eaacbcd87c5",
    123: "photo-1474979266404-7eaacbcd87c5",
    124: "photo-1474979266404-7eaacbcd87c5",
    125: "photo-1607532941433-304659e8198a",
    126: "photo-1607349913338-fca6f7fc42d0",
    127: "photo-1553456558-aff63285bdd1",
    128: "photo-1484154218962-a197022b5858",
    129: "photo-1474979266404-7eaacbcd87c5",
    130: "photo-1474979266404-7eaacbcd87c5",
    131: "photo-1474979266404-7eaacbcd87c5",
    132: "photo-1588166524941-3bf61a9c41db",
    133: "photo-1484154218962-a197022b5858",
    134: "photo-1547592180-85f173990554",
    135: "photo-1546069901-ba9599a7e63c",
    136: "photo-1607532941433-304659e8198a",
    137: "photo-1563636619-e9143da7973b",
    138: "photo-1550583724-b2692b85b150",
    139: "photo-1559561853-08451507cbe7",
    140: "photo-1550583724-b2692b85b150",
    141: "photo-1488477181946-6428a0291777",
    142: "photo-1553456558-aff63285bdd1",
    143: "photo-1488477181946-6428a0291777",
    144: "photo-1559561853-08451507cbe7",
    145: "photo-1559561853-08451507cbe7",
    146: "photo-1608686207856-001b95cf60ca",
    147: "photo-1626804475315-9644b37a2fe4",
    148: "photo-1626804475315-9644b37a2fe4",
    149: "photo-1559561853-08451507cbe7",
    150: "photo-1559561853-08451507cbe7",
    151: "photo-1589985270826-4b7bb135bc9d",
    152: "photo-1553456558-aff63285bdd1",
    153: "photo-1516448620398-c5f44bf9f441",
    154: "photo-1509440159596-0249088772ff",
    155: "photo-1549931319-a545dcf3bc73",
    156: "photo-1534620808146-d33bb39128b2",
    157: "photo-1586444248902-2f64eddc13df",
    158: "photo-1590301157890-4810ed352733",
    159: "photo-1555507036-ab1f4038808a",
    160: "photo-1509440159596-0249088772ff",
    161: "photo-1549931319-a545dcf3bc73",
    162: "photo-1555507036-ab1f4038808a",
    163: "photo-1743674452796-ad8d0cf38005",
    164: "photo-1516685018646-549198525c1b",
    165: "photo-1516685018646-549198525c1b",
    166: "photo-1551462147-ff29053bfc14",
    167: "photo-1608897013039-887f21d8c804",
    168: "photo-1551462147-ff29053bfc14",
    169: "photo-1574894709920-11b28e7367e3",
    170: "photo-1586444248902-2f64eddc13df",
    171: "photo-1586444248902-2f64eddc13df",
    172: "photo-1541518763669-27fef04b14ea",
    173: "photo-1516685018646-549198525c1b",
    174: "photo-1515471209610-dae1c92d8777",
    175: "photo-1516685018646-549198525c1b",
    176: "photo-1516685018646-549198525c1b",
    177: "photo-1534604973900-c43ab4c2e0ab",
    178: "photo-1534422298391-e4f8c172dddb",
    179: "photo-1516685018646-549198525c1b",
    180: "photo-1551754655-cd27e38d2076",
    181: "photo-1509440159596-0249088772ff",
    182: "photo-1509440159596-0249088772ff",
    183: "photo-1581798459219-318e76aecc7b",
    184: "photo-1581798459219-318e76aecc7b",
    185: "photo-1769259398041-516cd768c62d",
    186: "photo-1568254183919-78a4f43a2877",
}


def url_for_id(row_id: str) -> str | None:
    try:
        n = int(row_id.strip())
    except ValueError:
        return None
    slug = _PHOTOS.get(n)
    if not slug:
        return None
    return f"https://images.unsplash.com/{slug}{Q}"


def main() -> None:
    csv_path = HERE / "ingredient_types.csv"
    with csv_path.open(newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
        fieldnames = list(rows[0].keys()) if rows else []

    updated = 0
    for row in rows:
        u = url_for_id(row["id"])
        if u:
            row["image"] = u
            updated += 1

    with csv_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        w.writerows(rows)

    print(f"Wrote {updated} image URLs into {csv_path.name}")


if __name__ == "__main__":
    main()
