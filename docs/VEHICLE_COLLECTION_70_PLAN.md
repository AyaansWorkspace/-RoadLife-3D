# RoadLife 3D — 70-vehicle collection plan

Status snapshot for branch `roadlife-vortex-bespoke-model`.

## Exact collection arithmetic

| Collection segment | Count | Current source |
|---|---:|---|
| Existing showroom roster | 30 | `scripts/vehicle_roster.gd` |
| New showroom expansion | 20 | `scripts/vehicle_expansion_roster.gd` |
| Hidden-location exclusives | 4 | `scripts/vehicle_special_registry.gd` |
| Auction exclusives | 4 | `scripts/vehicle_special_registry.gd` |
| Manufacturer / special challenge legends | 5 | `scripts/vehicle_special_registry.gd` |
| One-of-One vehicles | 6 | `scripts/vehicle_special_registry.gd` |
| **Total vehicles** | **69** | 50 showroom + 19 special |
| 100% completion reward | 1 reward bundle, **not a vehicle** | The Eternal Automotive Legend |

The 100% completion reward must never be counted as a 70th vehicle. The final collection target is 69 individually obtainable vehicles plus the non-vehicle completion reward. This preserves the approved acquisition split of 50 showroom, 4 hidden, 4 auction, 5 manufacturer/special legends and 6 One-of-One.

## Existing showroom roster (30)
Kitsune GT; Komori Sport; Akari Rally; Harbor Touring; Tsukiyo Hyper; Mizuki Compact; Sora City; Kumo Hatch; Rei Sedan; Aoi Executive; Kaito Muscle; Raiden Coupe; Yoru Grand Tourer; Shiden EV; Hikari EV; Tsubaki Classic; Sakura Roadster; Kaze Track; Hayate Supercar; Onyx Offroad; Mori SUV; Tora Performance SUV; Nami Wagon; Fuji Rallycross; Ginga Prototype; Akuma Drift; Kitsune R Classic; Seiran Luxury; Kuro Sport Compact; Astra GT.

## New showroom expansion (20)
Akitsuki Type-R; Shogun RZ; Kaminari GT-RS; Mugen Streetline; Takara Drift Spec; Kitsune Rally X; Raiko GT3; Hayabusa LM; Kurogane V12; Aozora Hyper GT; Raiden E-Force; Kumo E-X; Tetsu 4x4; Kuma Trail XL; Mizuchi 6x6; Sazanami Estate; Tsuru Heritage; Hoshino Grand Luxe; Suiren Spider; Kokoro Track S.

## Visual quality work in this pass
- The shared visual factory receives a detail pass for hood character lines, vents, grille slats, rear valance, roof/deck accents, brake discs, calipers and wheel spokes.
- These are reusable procedural details, not a claim that all vehicles now have bespoke hand-authored production meshes.
- Vehicle-specific silhouettes, lighting signatures, cockpit details, UVs, LODs and collision meshes remain production tasks.

## Special vehicle registry counts
- Hidden locations: 4
- Limited auctions: 4
- Manufacturer/special challenge legends: 5
- One-of-One: 6
- Total special vehicles: 19

## One-of-One restrictions
One-of-One vehicles are never purchasable, auctionable, upgradeable, or randomly awarded. Each has a dedicated mastery acquisition path.

## Validation still required
Run the project in Godot 4.8 and verify:
1. Both showroom roster builders return 30 and 20 entries respectively.
2. Design IDs are unique and span 1–50.
3. Special registry returns 19 unique IDs with the 4/4/5/6 acquisition split.
4. Every visual factory detail node is positioned correctly and has no overlap or invalid dimensions.
5. Import, runtime and Android performance are tested on the target device before calling this production-ready.
