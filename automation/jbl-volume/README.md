# JBL Flip 6 volume fix

My JBL Flip 6 advertised Bluetooth absolute volume, but moving the volume slider didn’t always change how loud it sounded. I added a [WirePlumber rule](90-jbl-flip-6-software-volume.conf.in) that clears `bluez5.hw-volume` for this speaker. PipeWire then adjusts the audio level before sending it over Bluetooth.

I matched the speaker’s exact card name so my other devices keep their usual volume controls. This works independently of my [system-wide volume keys](../volume-all/).

## Using the rule

With the speaker connected, run `pactl list short cards` and identify its `bluez_card.` name. From this folder, run the following with your own card name in place of the example.

```sh
python3 install.py bluez_card.02_00_00_00_00_01
```

The [installer](install.py) writes the rule under `~/.config/wireplumber/wireplumber.conf.d/`, respecting `XDG_CONFIG_HOME`. It refuses to overwrite an existing file. The card name contains a Bluetooth address, so keep the generated file private.

Turn the speaker down first. Run `systemctl --user restart wireplumber` when a brief audio interruption is convenient, then reconnect the speaker and try the slider. To undo the change, move the generated file out of the configuration directory and restart WirePlumber again.

## Testing

Run `python3 test.py -v` with PyGObject, WirePlumber 0.5 and PipeWire’s `spa-json-dump`. The [tests](test.py) use WirePlumber’s rule matcher with simulated devices. They don’t connect to a speaker or change the running audio session.
