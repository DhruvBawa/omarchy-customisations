# Hyprland appearance

I removed window borders and reduced the inner and outer gaps from 5 and 10 to 3 and 6. I use 20-pixel rounded corners and a slight change in opacity to show focus. Active windows are 96% opaque, inactive ones 93% and fullscreen windows 100%.

I enabled shadows here and use [a separate window rule](../windows/) to suppress them everywhere except my floating Yazi terminal. Without that rule, the shadow setting applies more broadly.

I also reused Omarchy’s `easeOutQuint` curve for two animations. Workspaces slide horizontally and new windows grow from the centre. I left the closing animation alone.

## Check the configuration

Run `lua test.lua` and `./verify.sh` from this folder on Omarchy. The verifier loads the installed appearance defaults, [my overrides](appearance.lua) and the window rules into a temporary Hyprland configuration.

To use the module, copy `appearance.lua` to `~/.config/hypr/personal/` and add `require("hypr.personal.appearance")` at the end of `looknfeel.lua`. The module relies on Omarchy loading its animation curves first.
