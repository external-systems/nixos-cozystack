# Host requirements

What a NixOS node needs beside a Kubernetes distribution. Each line says
how it is known.

## Every variant

| Need | NixOS | Known from |
|---|---|---|
| `br_netfilter`, IP forwarding, raised inotify and file limits | `boot.kernelModules`, `boot.kernel.sysctl` | cozystack's docs; set in every run |
| No telemetry from a test | `telemetry.disabled`, `--disable-telemetry` | the source |

## `isp-full-generic`

Proven on 2026-12-20 (cozystack v1.8.0, k3s 1.36, kernel 6.18): with
these lines 98 of 98 HelmReleases became ready.

| Need | NixOS | Why | Known from |
|---|---|---|---|
| Open vSwitch and Geneve modules | `boot.kernelModules = ["openvswitch" "geneve" "vport_geneve"]` | cozystack turns Kube-OVN's own module loading off | set before the run |
| `/lib/modules` | a link to `/run/current-system/kernel-modules/lib/modules` | charts mount the host path | set before the run |
| DRBD 9 | `boot.extraModulePackages = [config.boot.kernelPackages.drbd]`, modules `drbd` and `drbd_transport_tcp` | LINSTOR's loader builds the module in a container, which cannot work here | set before the run |
| DRBD without a user-mode helper | `boot.extraModprobeConfig = "options drbd usermode_helper=disabled"` | the loader refuses a host-loaded DRBD without it | the run: satellites in `CrashLoopBackOff` until set |
| A directory `/usr/src` | `systemd.tmpfiles` | the satellite mounts it as an existing directory | the run: `FailedMount` until made |
| containerd `device_ownership_from_security_context = true` | a drop-in file in k3s' `config-v3.toml.d` | KubeVirt's disk import opens a block device as a non-root user | the run: `Permission denied` until set |
| KVM | `kvm_amd` or `kvm_intel`, `vhost_net`, `tun` | KubeVirt | set before the run |
| iSCSI, multipath, NFS client, LVM thin | `services.openiscsi`, `services.multipath`, `boot.supportedFilesystems`, `services.lvm.boot.thin` | cozystack's docs | set before the run |
| An empty disk per storage node | hardware | LINSTOR's pool | the run used LVM thin |

The last three "the run" lines were set by hand in the running lab. As
NixOS options they are written but not yet run from a fresh boot.

Nothing needed a change in cozystack.

- `/opt/cni/bin` and `/etc/cni/net.d` do not exist on NixOS. The charts
  create and fill them, and k3s without flannel reads them.
- ZFS pools for LINSTOR are not tried.
- The module will turn these lines into options and into checks: an
  error when a needed host feature is off ([design](design.md)).

## `isp-hosted-slim`

Proven on 2026-12-19 and, air-gapped, on 2026-12-20: nothing beside
the "every variant" lines. The cluster brings its own Cilium.

## Size

Measured, two nodes:

| Variant | Memory | Disk for images | Images |
|---|---|---|---|
| `isp-hosted-slim` | about 650 MiB for cozystack's pods; the server's use rose by 1.3 GB | about 1.7 GB | 21 |
| `isp-full-generic` | 9.1 GB used on the server, 3.5 GB on the second node | about 17 GB per node | 106 |
