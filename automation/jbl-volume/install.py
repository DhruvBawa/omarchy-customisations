"""Install the rule for one Bluetooth card without storing its address in Git."""
import argparse
import os
from pathlib import Path
import re

TEMPLATE = Path(__file__).with_name("90-jbl-flip-6-software-volume.conf.in")


def install(card, config_home):
    if not re.fullmatch(r"bluez_card\.(?:[0-9A-Fa-f]{2}_){5}[0-9A-Fa-f]{2}", card):
        raise ValueError("Expected a Bluetooth card name from pactl list short cards.")
    rule = TEMPLATE.read_text().replace("@CARD_NAME@", card)
    folder = config_home / "wireplumber" / "wireplumber.conf.d"
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / TEMPLATE.stem
    with path.open("x") as output:
        output.write(rule)
    return path


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("card", help="Exact bluez_card name of the speaker")
    args = parser.parse_args()
    home = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    try:
        print(install(args.card, home))
    except (OSError, ValueError) as error:
        parser.error(str(error))
