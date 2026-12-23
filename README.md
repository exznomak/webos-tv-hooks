# webOS TV hooks

Small boot scripts for a **rooted** LG TV: more free memory, less background noise. Written for and used on an
OLED B5 with webOS 25 (10.3.2). Other models and firmware may use different paths and service names.

> **At your own risk.** These run as root and turn off parts of LG's software. Read a script before you install it,
> install one at a time, and keep SSH working so you can undo it. Nothing here roots a TV.

| Folder | What it does |
|---|---|
| [zram-swap](zram-swap/) | 1 GiB compressed swap in RAM, used before LG's swap on flash, and gentler swapping |
| [preload-trim](preload-trim/) | Stops LG from keeping apps you don't use loaded in memory |
| [snappy](snappy/) | Keeps a list of voice, telemetry and other services off |
| [block-alexa](block-alexa/) | Hides the built-in Alexa app so it can't start |
| [cec-route](cec-route/) | Not a boot hook: switches a soundbar or receiver to a chosen HDMI-CEC device |

## Install

You need root with the [Homebrew Channel](https://github.com/webosbrew/webos-homebrew-channel) and SSH. Its startup
script runs everything in `/var/lib/webosbrew/init.d/` at boot. File names there must not contain a dot.

Each script expects its own folder in `/var/lib`. From a computer, for example for `zram-swap`:

```sh
ssh root@TV 'mkdir -p /var/lib/zram-swap'
scp -O zram-swap/* root@TV:/var/lib/zram-swap/
ssh root@TV 'chmod +x /var/lib/zram-swap/*.sh && ln -s /var/lib/zram-swap/zram-swap.sh /var/lib/webosbrew/init.d/70-zram-swap'
```

| Folder | Link this script | As |
|---|---|---|
| `snappy` | `apply.sh` | `66-snappy` |
| `preload-trim` | `apply.sh` | `68-preload-trim` |
| `zram-swap` | `zram-swap.sh` | `70-zram-swap` |
| `block-alexa` | `block.sh` | `74-block-alexa` |

Restart the TV. Each script writes what it did to `boot.log` in its folder.

## Before you use them

- **snappy:** go through `units.list` and `binaries.list` first. They turn off voice control, ThinQ AI, printing over the
  network, sports alerts and more. Do not add `uploadd` or `wowplay`: on this TV the Sound settings then hang for 8 seconds.
- **preload-trim:** edit `APPS`. The list includes Netflix, Prime Video, live TV and HDMI 1. They still work but start slower.
- **zram-swap:** do not turn off LG's own flash swap. It stays as overflow.
- **cec-route:** run `sh route.sh "Device name" com.webos.app.hdmi2` while that input is on screen.

## Undo

The top of each script has its undo steps. `snappy` has `undo.sh`. To stop any boot hook, remove its link from
`/var/lib/webosbrew/init.d/` and restart the TV. `snappy`, `preload-trim` and `block-alexa` also skip themselves when
a file named `disabled` is in their folder.

Not affiliated with LG. MIT license, see [LICENSE](LICENSE).
