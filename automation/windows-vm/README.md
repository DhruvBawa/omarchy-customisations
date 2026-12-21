# Windows VM isolation

I wanted to run Windows apps without giving the guest routine access to my other devices, clipboard or microphone. Binding RDP to localhost limits who can connect **to** the VM. I also needed to control what the VM could reach **from** its network bridge.

## What happens on launch

1. My [Omarchy wrapper](bin/omarchy) routes `omarchy windows vm launch` through [a launch check](bin/omarchy-windows-vm). It stops if the RDP filter is missing or the network service fails.
2. The [systemd service](security/omarchy-windows-network.service) runs a [Python check](security/check-config.py) against Docker Compose’s resolved configuration. I check the bridge name, loopback bindings, host mounts, devices, capabilities and sharing settings so a changed configuration can’t silently bypass those checks.
3. [nftables](security/vm-network.nft) restricts new connections from `omwin0` to the host and selected local address ranges. It allows replies and a host DNS exception, and blocks TCP port 5900 towards the VM on the host and forwarding paths. Public internet access remains possible.
4. My [FreeRDP filter](secure-rdp/xfreerdp3) keeps display, keyboard and sound output, strips microphone and clipboard options, and disables drive sharing. Unknown options stop the connection.

The container still has its storage and shared directory mounts. Disabling Samba and RDP drive sharing doesn’t remove those mounts. The wrappers only guard launches that go through them.

## Repository version

This is a sanitised example for Omarchy 4.6.1-1. The [Compose fixture](example.compose.yaml) is for offline tests. It omits credentials and uses an example UID. The firewall uses a documentation address for DNS. Review the UID, resolver, bridge and host paths together before adapting these files. Keep the service, its helpers and Compose configuration under root control.

I adapted the older command-line filter to read and forward arguments through standard input, as the current launcher does. This version uses trust on first use for the local certificate. The first connection must be trusted. A changed certificate needs review. The separate readiness probe from the older wrapper is omitted, so a slow guest may need a retry.

## Offline checks

Run from this folder with Python 3, Docker Compose, systemd and nftables. The tests use simulated RDP input and a mock client. The last command requires unprivileged user namespaces.

```bash
python3 test.py -v
systemd-analyze verify --man=no security/omarchy-windows-network.service
unshare --user --map-root-user --net nft --check --file security/vm-network.nft
```

These checks don’t start Windows or verify traffic through a running VM.
