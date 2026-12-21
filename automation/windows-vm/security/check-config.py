#!/usr/bin/python3
"""Check selected restrictions before loading the VM bridge rules."""
import json
from pathlib import Path
import subprocess

COMPOSE = Path("/var/lib/omarchy/windows/docker-compose.yml")
# Example only. Set this to the VM owner's numeric UID before deployment.
OWNER_UID = 1000
MOUNTS = COMPOSE.parent / "mounts/users" / str(OWNER_UID)


def require(condition, reason):
    if not condition:
        raise SystemExit("Windows VM configuration rejected: " + reason)


def validate(config):
    require(set(config["services"]) == {"windows"}, "unexpected services")
    vm = config["services"]["windows"]
    env = vm["environment"]
    require(env.get("SAMBA") == "N" and env.get("PROTECT") == "Y", "sharing or console policy")
    require(not vm.get("privileged"), "privileged container")
    for key in ("network_mode", "pid", "ipc"):
        require(vm.get(key) != "host", key)
    require(set(vm.get("cap_add", [])) <= {"NET_ADMIN"}, "extra capabilities")
    devices = vm.get("devices", [])
    require(len(devices) == 2 and {d["source"] for d in devices} ==
            {"/dev/kvm", "/dev/net/tun"}, "device access")
    mounts = vm.get("volumes", [])
    expected = {(str(MOUNTS / name), "/" + name) for name in ("storage", "shared")}
    require(len(mounts) == 2 and all(v["type"] == "bind" for v in mounts) and
            {(v["source"], v["target"]) for v in mounts} == expected, "host mounts")
    for port in vm.get("ports", []):
        require(port.get("host_ip") == "127.0.0.1" and int(port["target"]) in (3389, 8006),
                "port exposure")
    require(set(vm.get("networks", {})) == {"default"}, "network membership")
    network = config["networks"]["default"]
    require(network.get("name") == "omarchy-windows-secure" and
            network.get("driver") == "bridge" and
            network.get("driver_opts", {}).get("com.docker.network.bridge.name") == "omwin0",
            "bridge mismatch")


def main():
    info = COMPOSE.lstat()
    require(not COMPOSE.is_symlink() and COMPOSE.is_file() and info.st_uid == 0
            and not info.st_mode & 0o022, "unprotected Compose file")
    result = subprocess.run(
        ["/usr/bin/docker-compose", "-f", str(COMPOSE), "config", "--format", "json"],
        capture_output=True, text=True,
    )
    require(result.returncode == 0, "Compose validation failed")
    validate(json.loads(result.stdout))
    print("Windows VM configuration restrictions verified.")


if __name__ == "__main__":
    main()
