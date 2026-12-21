# Network latency fallback

Omarchy pings Cloudflare (`1.1.1.1`) to measure internet latency. Some networks filter those requests, so I could browse the web while the panel showed a timeout.

<img src="../../assets/screenshots/network.png" alt="Network panel showing sample latency, transfer rates and connection details" width="500">

I [changed the panel](latency.patch) to call [my Bash helper](network-status). It pings Google (`8.8.8.8`) alongside Omarchy’s check and keeps Cloudflare’s reading whenever it’s available. If both pings fail, it tries HTTPS connections to Google and then Cloudflare, converting curl’s `time_connect` from seconds to milliseconds.

The fallback fills only an empty `internet_ping_ms` field. TCP connection time can include DNS lookup, so the panel’s Ping and Loss figures reflect a mix of probes. They can’t tell me how many ICMP packets were lost.

## Build and test

I ported the helper from my older clone to Omarchy 4.6.1-1. The build copies the installed network panel, applies the patch and validates the result in `build/dhruv.network/`. This keeps Omarchy’s current Wi-Fi and captive portal handling.

```sh
./build.sh
python3 test.py -v
```

The build uses Git, jq and Omarchy’s plugin validator. The tests substitute local commands for Omarchy, ping and curl, so they work offline.

## Optional installation

Run `./install.sh` to build and copy the widget to `~/.config/omarchy/plugins/dhruv.network/`. It stops if that path exists. Then run `omarchy plugin enable dhruv.network` to switch to the clone. To switch back, enable `omarchy.network`.

Opening the panel sends the extra Google ping even when Cloudflare responds. The TCP checks require curl and run only when both ping readings are unavailable.
