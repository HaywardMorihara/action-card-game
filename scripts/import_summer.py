"""Install the original standard sheets for the Mosswood sample."""
import argparse
from pathlib import Path
from zipfile import ZipFile

DESTINATION = Path(__file__).resolve().parents[1] / "assets" / "summer"
VILLAGE = (
    "summer_village_v1.0/assets/houses.png",
    "summer_village_v1.0/characters/food_merchant_spritesheet.png",
    "summer_village_v1.0/assets/market_assets.png",
    "summer_village_v1.0/assets/nature_assets.png",
    "summer_village_v1.0/tiles/cobblestone_tiles_brown.png",
    "summer_village_v1.0/tiles/wooden_fence.png",
)
PLAINS = (
    "summer_plains_v1.0_standard/assets.png",
    "summer_plains_v1.0_standard/tiles.png",
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("village", type=Path, help="summer_village_v1.0.zip")
    parser.add_argument("plains", type=Path, help="summer_plains_v1.0_standard.zip")
    args = parser.parse_args()
    sheets = {}
    for archive, paths in [(args.village, VILLAGE), (args.plains, PLAINS)]:
        with ZipFile(archive) as pack:
            for path in paths:
                if path not in pack.namelist():
                    parser.error(f"{archive} is missing {path}. Check the standard edition.")
                sheets[Path(path).name] = pack.read(path)
    DESTINATION.mkdir(parents=True, exist_ok=True)
    for name, data in sheets.items():
        (DESTINATION / name).write_bytes(data)
    print(f"Installed {len(sheets)} sheets. Run Godot's editor import next.")


if __name__ == "__main__":
    main()
