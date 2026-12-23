# webOS TV hooks

Small scripts that make a **rooted** LG TV feel quicker. They free memory and switch off LG background features that you
may not use. They run each time the TV starts.

Made for and used on an LG OLED B5 with webOS 25 (10.3.2). Other models may name things differently.

> **Read this first.** The scripts run with full control over the TV and switch off parts of LG's software. Use them at
> your own risk, install **one at a time**, and restart and test the TV after each one. Every script can be undone.

## Is this for me?

You need an LG TV that is **already rooted** and has the **Homebrew Channel** app. Rooting means getting full access to
the TV. This project does not do that. If you have not done it, start at [webosbrew.org](https://www.webosbrew.org/).

## What each script does

| Script | What you get | What you lose |
|---|---|---|
| **zram-swap** | More room in memory, so apps stay open longer. **Start with this one.** | A little processor time |
| **preload-trim** | Apps you do not use no longer sit in memory | Those apps open more slowly |
| **block-alexa** | The built-in Alexa cannot start | Alexa |
| **snappy** | Less running in the background | Voice control, ThinQ AI, sports alerts, network printing and more |

There is also **cec-route**, for people with a soundbar or receiver. See the end of this page.

## 1. Connect to the TV

1. On the TV open **Homebrew Channel**, then its **settings** (gear icon). Turn on **SSH Server** and restart the TV.
2. Find the TV's IP address in its network settings. It looks like `192.168.1.50`.
3. On your computer open a terminal. On Windows, open the Start menu and type **PowerShell**. On a Mac, open **Terminal**.
4. Type this with your TV's address and press Enter:

```sh
ssh root@192.168.1.50
```

The first time, type `yes`. The usual Homebrew Channel password is `alpine`. You see nothing while you type it.

Everything below is typed in this window. You are now working **on the TV**, so copy the commands exactly.

## 2. Install a script

Copy the whole block for **one** script, paste it into the window and press Enter.

**zram-swap**

```sh
mkdir -p /var/lib/zram-swap && cd /var/lib/zram-swap
curl -fsSLO https://raw.githubusercontent.com/exznomak/webos-tv-hooks/main/zram-swap/zram-swap.sh
chmod +x *.sh
ln -s /var/lib/zram-swap/zram-swap.sh /var/lib/webosbrew/init.d/70-zram-swap
```

**preload-trim**: first read "Choose what to switch off" below.

```sh
mkdir -p /var/lib/preload-trim && cd /var/lib/preload-trim
curl -fsSLO https://raw.githubusercontent.com/exznomak/webos-tv-hooks/main/preload-trim/apply.sh
chmod +x *.sh
ln -s /var/lib/preload-trim/apply.sh /var/lib/webosbrew/init.d/68-preload-trim
```

**block-alexa**

```sh
mkdir -p /var/lib/block-alexa && cd /var/lib/block-alexa
curl -fsSLO https://raw.githubusercontent.com/exznomak/webos-tv-hooks/main/block-alexa/block.sh
chmod +x *.sh
ln -s /var/lib/block-alexa/block.sh /var/lib/webosbrew/init.d/74-block-alexa
```

**snappy**: first read "Choose what to switch off" below.

```sh
mkdir -p /var/lib/snappy && cd /var/lib/snappy
curl -fsSLO https://raw.githubusercontent.com/exznomak/webos-tv-hooks/main/snappy/apply.sh
curl -fsSLO https://raw.githubusercontent.com/exznomak/webos-tv-hooks/main/snappy/undo.sh
curl -fsSLO https://raw.githubusercontent.com/exznomak/webos-tv-hooks/main/snappy/units.list
curl -fsSLO https://raw.githubusercontent.com/exznomak/webos-tv-hooks/main/snappy/binaries.list
chmod +x *.sh
ln -s /var/lib/snappy/apply.sh /var/lib/webosbrew/init.d/66-snappy
```

Then restart the TV: turn it off, unplug it for a few seconds, and plug it in again.

## 3. Check that it works

Wait about five minutes after the TV starts, connect again and look at the script's log. For zram-swap:

```sh
cat /var/lib/zram-swap/boot.log
```

You should see a line with today's date. For the others, use their folder name. Then try the apps, inputs and sound
settings that you use.

## Choose what to switch off

Do this after you paste the install block and **before** you restart the TV. The TV has a simple text editor called `vi`:
press `i` to type, then `Esc`, then type `:wq` and press Enter to save.

- **preload-trim:** `vi /var/lib/preload-trim/apply.sh`. Find the line that starts with `APPS=` and remove the names of
  apps that you use often. The list has Netflix, Prime Video, live TV, the HDMI 1 input, AirPlay, LG Channels and more.
- **snappy:** `vi /var/lib/snappy/units.list` and `vi /var/lib/snappy/binaries.list`. Remove the lines for features that
  you want to keep. Do **not** add `uploadd` or `wowplay`: the TV's Sound settings then hang for 8 seconds.

## Undo

Connect to the TV as in step 1, use the lines for your script, then restart the TV.

| Script | Commands |
|---|---|
| zram-swap | `rm /var/lib/webosbrew/init.d/70-zram-swap` |
| preload-trim | `sh /var/lib/preload-trim/apply.sh undo` then `rm /var/lib/webosbrew/init.d/68-preload-trim` |
| block-alexa | `rm /var/lib/webosbrew/init.d/74-block-alexa` |
| snappy | `sh /var/lib/snappy/undo.sh` |

## Problems

| What you see | What to do |
|---|---|
| `Connection refused` or no answer | Check the IP address, that SSH Server is on, and that the TV is on |
| `Permission denied` | Wrong password, or your TV was set up to use a key instead |
| `ln: ... File exists` | The script is already installed. That is fine. |
| No `boot.log` | The script did not run. Check that `ls /var/lib/webosbrew/init.d/` shows its name, then restart again. |
| Something on the TV stopped working | Undo the last script you added and restart |

## cec-route: switch a soundbar to a device plugged into it

This one does not run at boot. It helps when a player is plugged into a soundbar or receiver, and the soundbar does not
switch to it by itself. Install it:

```sh
mkdir -p /var/lib/cec-route && cd /var/lib/cec-route
curl -fsSLO https://raw.githubusercontent.com/exznomak/webos-tv-hooks/main/cec-route/route.sh
```

Run it while the soundbar's HDMI input is on the screen. Use the device name from the TV's input list and the number of
the HDMI port:

```sh
sh /var/lib/cec-route/route.sh "OSMC" com.webos.app.hdmi3
```

## More

Each script explains itself in the comments at its top. Not affiliated with LG. MIT license, see [LICENSE](LICENSE).
