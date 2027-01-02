# Linux kernel driver that aims to add support for FANATEC devices

- [Quick Start](#quick-start)
- [Known devices](#known-devices)
- [Installation](#installation)
- [List of compatible games](#list-of-compatible-games)
- [Implementation](#implementation)
- [Device specific](#device-specific)
- [Troubleshooting](#troubleshooting)
- [Contact](#contact)
- [Disclaimer](#disclaimer)

## Quick Start

For full features - FFB, Fanatec SDK (optional with FullForce and improved LEDs support):

1. Set base to PC mode (red LED) and install driver:
   `sudo ./install.sh`, or `make && sudo make install`; then
   `sudo udevadm control --reload-rules && sudo udevadm trigger`   
   See [Installation](#installation).
2. Use Proton >= 10.0-2 so HIDRAW is enabled for Fanatec wheel bases by default.   
   See [Implementation](#implementation).
3. Optional: Per game prefix, install FullForce / SDK-LED shim:
   `./setup_ftec_fwfilter.sh --proton <APPID>`   
   See [fwfilterusb-wine](https://github.com/gotzl/fwfilterusb-wine) and [Implementation](#implementation).

## Known devices

The Wheel Base should be set to 'PC mode' for the driver to be selected (CSL Elite and CSL DD: red LED)

* 0EB7:0E03 FANATEC CSL Elite Wheel Base
* 0EB7:0005 FANATEC CSL Elite Wheel Base PS4
* 0EB7:0020 FANATEC CSL DD / DD Pro / ClubSport DD Wheel Base
* 0EB7:6204 FANATEC CSL Elite Pedals
* (experimental: 0EB7:6205 FANATEC CSL Pedals Loadcell)
* (experimental: 0EB7:6206 FANATEC CSL Pedals LC V2 Loadcell)
* (experimental: 0EB7:0001 FANATEC ClubSport Wheel Base V2)
* (experimental: 0EB7:0004 FANATEC ClubSport Wheel Base V2.5)
* (experimental: 0EB7:183b FANATEC ClubSport Pedals V3)
* (experimental: 0EB7:0006 Podium Wheel Base DD1)
* (experimental: 0EB7:0007 Podium Wheel Base DD2)
* (experimental: 0EB7:0011 CSR Elite/Forza Motorsport Wheel Base)
* (experimental: 0EB7:0197 Porsche 911 Turbo S / GT3 RS V2 Wheel)

Untested ids taken from the Windows driver package; only the device family is
known. Reports from owners are welcome:

* (untested: 0EB7:038E FANATEC ClubSport Wheel Base V1)
* (untested: 0EB7:0002 CSL family Wheel Base)
* (untested: 0EB7:0E04 CSL family Wheel Base, newer generation)
* (untested: 0EB7:0E05, 0EB7:0E06, 0EB7:0E07 DD family Wheel Base)
* (untested: 0EB7:0008 to 0EB7:000C, handled like ClubSport Wheel Base V2.5)
* (untested: 0EB7:1839 ClubSport Pedals family)
* (untested: 0EB7:1A95 CSL Pedals family)

## Installation

### Dependencies
This is a `out-of-tree` kernel module. Building it depends on
* compiler (gcc)
* make
* kernel-headers
* evdev-joystick

Examples of installing kernel-headers/evdev-joystick for some distros:   
Debian/Ubuntu: `sudo apt install linux-headers-generic joystick` or `sudo apt install linux-headers-$(uname -r) joystick`   
Fedora: `sudo dnf install kernel-devel`   
Arch: `pacman -S linux-headers joyutils`   
SteamOS: `pacman -S linux-neptune-611-headers`   

### Compile and install the driver

Manually
```sh
make  # or `make LLVM=1` in case clang was used to compile the kernel (like in CachyOS)
sudo make install
```

Or using **DKMS**
```sh
sudo ./install.sh
```

Reload the new udev rules, depending on the Linux distribution, without rebooting:

```sh
sudo udevadm control --reload-rules && sudo udevadm trigger
```

This installs the kernel module `hid-fanatec.ko` in the `hid` dir of the running kernel and puts `71-fanatec.rules` into `/etc/udev/rules.d`.
The rule grants hidraw access to the active user via `uaccess`/systemd-logind, keeps the `games` group as a fallback for systems without systemd-logind, and uses the `games` group for write access to the sysfs attributes.
It also sets deadzone/fuzz to 0 so that any wheel input is detected immediately.
The driver should get loaded automatically when the wheel is plugged.

### Secure Boot

Consult your distros docu on how to sign kernel modules or disable Secure Boot.

### Packaging

If you don't want to compile and install manually, following is a list of known packaged distributions.

| System | Package |
| ------ | ------- |
| AUR | [`hid-fanatecff-dkms`](https://aur.archlinux.org/packages/hid-fanatecff-dkms) |

## List of compatible games

Games that are expected to work (tested by me and others more or less regularly):

| Game | compat-layer | libinput-FFB | hidraw-FFB | hidraw-FanatecSDK | Notes |
| ---- | ------------ | ----------   | ---------- | ----------------- | ----- |
| AC   | proton       |  yes         |  yes       |     no            |       |
| ACC  | proton       |  yes(*)      |  yes       |     yes           |       |
| ACE  | proton       |  no, crash on startup | yes | yes | |
| AC Rally  | proton       |  no, crash on startup | yes | yes | |
| Automobilista (AMS) | proton | ? | yes | no | Some cars (e.g. MINI Safety Car) may need negative RealFeel `Kf`; see [Troubleshooting](#troubleshooting) |
| Automobilista 2 | proton | no, crash on startup | yes | yes | |
| BeamNG.drive    | native | yes | - | - | |
| BeamNG.drive    | proton | yes | yes | no |  |
| DiRT 4          | proton | yes | ? | ? | |
| DiRT Rally 2(**)| proton | no, crash on stage-load | yes | no | |
| WRC(**)         | proton | no, crash on startup | yes | yes | can't be played anymore due to anti-cheat |
| F1 2020/2021    | proton | no, weak/wrong FFB | yes | yes | |
| F1 2X           | proton | no, crash on startup | yes | yes |  |
| Forza Horizon 5 | proton | yes | yes | no | restart required after input remapping |
| JDM             | proton | no (***) | yes | no | |
| Le Mans Ultimate| proton | no, crash on startup | yes | yes | needs custom proton (GE-Proton10-34-LMU-hid_fixes), needs FFB set to `inverted` |
| rFactor2        | proton | yes | yes | yes | need to set negative FFB strength |
| Rennsport       | wine/proton | no, crash on startup | yes | yes | |
| RRRE            | proton | yes | yes | yes | |
| Wreckfest       | proton | yes | ? | ? | |

The `libinput-FFB` denotes if the game/FFB works when using Windows input device derived from libinput/SDL.   
The `hidraw-FFB` column denotes if the game/FFB works when using Windows input device derived from hidraw device.
In case of the latter, the `hidraw-FanatecSDK` column denotes if the FanatecSDK is able to drive LEDs/display.

(* input devices can get mixed-up; best have only the wheel-base connected and always use the same USB-slot)   
(** uses experimental FF_FRICTION effect)   
(*** axes input behave like buttons with libinput/SDL)    

## Implementation  

### Integration with Linux Kernel Subsystems  

This driver implements a [Linux force-feedback (FF) driver](https://www.kernel.org/doc/html/latest/input/ff.html), allowing force-feedback effects to be uploaded via the standard Linux libinput API. These effects are translated into a custom HID protocol and sent to the device asynchronously, using a timer that defaults to 2ms.  

Supported are a bunch of effects, the code is largely copy-pasted/adapted from [new-lg4ff](https://github.com/berarma/new-lg4ff).  
Currently, FF_FRICTION and FF_INERTIA effects have experimental support in this driver.

Additionally, the driver integrates with the [Linux LED interface](https://www.kernel.org/doc/html/latest/leds/leds-class.html), enabling control of the RPM and other LEDs found on most Fanatec wheel rims. This is achieved by writing to the appropriate `sysfs` files. Further details on these and other `sysfs` files exposed by the driver can be found in the [Device-Specific Section](#device-specific).  

### Integration with Wine/Proton  

Wine/Proton provides multiple methods for accessing HID devices. Typically, it interfaces with the Linux libinput subsystem either directly or through SDL, using this information to create a corresponding Windows input device. While this allows games to utilize HID and force-feedback functionality, it does not support LEDs or other advanced features.  

Notably, the Fanatec SDK—used by certain games—often encounters issues when interacting with the Windows input device created in this manner.  

As an alternative, Wine/Proton can use [HIDRAW](https://docs.kernel.org/hid/hidraw.html) to create Windows input devices directly from a device’s HID descriptor. This approach allows Wine/Proton to communicate with the device as if running in a native Windows environment, enabling proper interaction with the Fanatec SDK for LED and display control.  

For force feedback to function correctly in Wine/Proton using HIDRAW, the HID descriptor must expose [HID PID](https://www.usb.org/document-library/device-class-definition-pid-10-0) functionality. To achieve this, the driver extends the device's HID descriptor with the necessary HID PID components and exposes them through the HIDRAW interface. HID PID commands from Wine/Proton are intercepted, translated into the custom HID protocol, and sent to the device. All other communication is directly passed through.  

#### Enabling/Switching between libinput/SDL and HIDRAW

##### wine-vanilla
By default, HIDRAW is not enabled in wine. To enable it, see the [EnableHidraw registry key](https://gitlab.winehq.org/wine/wine/-/wikis/Useful-Registry-Keys).  

##### wine-proton
The Proton wine fork maintains a hardcoded list of devices for which HIDRAW is enabled and from Proton 10.0-2 onwards, HIDRAW is enabled for Fanatec wheel bases by default.
Prior versions of Proton will fall back to the Linux libinput/SDL method.
To force using libinput/SDL set `PROTON_DISABLE_HIDRAW=1 %command%` as launch-option.

#### FullForce and improved LEDs (FWFilterUsb)

The Fanatec SDK needs to access the `fwfilterusb.sys` driver for some functionallity like `FullForce` and correct RGB LED behavior.   
For wine, the [fwfilterusb-wine](https://github.com/gotzl/fwfilterusb-wine) project was created, which emulates `fwfilterusb.sys` as a Wine driver.
It can be installed in a games `WINEPREFIX` with the installer script povided by the project. See the README of the project for further details.

## Device specific

Advanced functions of wheels/bases are available via sysfs. Generally, these files should be writable by users in the `games` group. Base sysfs path:

`/sys/module/hid_fanatec/drivers/hid:fanatec/0003:0EB7:<PID>.<ID>/`

Note: Every wheel registers two IDs. Only the first ID points to the real device.


### Common

* Set/get range: echo number in degrees to `range`
* Get rim id of mounted wheel: `rim_id` (rim index byte as sent by the wheel-base, e.g. `18` for CSL WRC)
* Get wheel type: `wheel_type` (Fanatec SDK/Windows driver wheel-base family id)
* Get firmware versions: `fw_version` (base), `fw_version_rim`
* Tuning menu (experimental): `ftec_tuning/*` 
  * Get/set 'standard'/'advanced' mode: `advanced_mode`
  * Get/set tuning menu slot: echo `auto` or `1`-`5` into `SLOT`
  * Reset all tuning sets by echoing anything into `RESET`
  * Values get/set: `BLI DPR DRI FEI FF FOR SEN SHO SPR ...` (files depend on wheel-base)
  * Force Feedback Scaling `FFS` (not available on all DD wheel bases)
    * `0` `Lin` Linear mode
    * `1` Peak mode (default)
  * Analogue Paddles `ACP` (read only on wheels with mode selector switch)
    * `1` `CbP`: Clutch bite point left & right, paddle work in parallel (default)
    * `2` `CH`: Clutch / Handbrake
    * `3` `Bt`: Brake / Throttle
    * `4` `AnA`: Mappable analog axes, shared and interferes with analog ministick if present
* Display: echo string to `display` (empty string turns display off)
* Center calibration (only tested on CSL DD): echo anything to `CENTER`

### Wheel rims (experimental)

Wheel-rim dependent functions are exposed on a separate class device, created when a
supported wheel is plugged in and removed when it is unplugged. Note: Some wheel movement
may be required to create the directory:
* `ftec_wheel/0003:0EB7:<PID>.<ID>/*`, also
* `/sys/class/ftec_wheel/0003:0EB7:<PID>.<ID>/`

* `name`: human-readable wheel rim name
* Single-color rim LEDs: `<hiddev>:<rim_id>:RPM<n>/brightness` (0/1)
* Multicolor (RGB) rim LEDs: `<hiddev>:<rim_id>:RGB:RPM<n>/` with `multi_intensity`, `red`, `green`, `blue`
  * `RPM1..9`: LED strip above the display
  * `RFLAG1..3` / `LFLAG1..3`: flag LEDs left/right of the display

### CSL Elite Base

* RPM LEDs: `leds/<hiddev>::RPM<n>/brightness` (n from 1 to 9)

### CSL Elite pedals

* Loadcell adjustment: `load`

### ClubSport Pedals V3

* pedal vibration: `rumble`
  * 0xFFFF00 -> both pedals should rumble
  * 0xFF0000 -> throttle pedal rumble
  * 0xFF00 -> break pedal rumble
  * 0 -> stop rumble

### Controlling advanced functions

To access advanced functions from user space please see the [hid-fanatecff-tools](https://github.com/gotzl/hid-fanatecff-tools) project which also aims to support LED/Display access from games.
Note that some games natively support LEDs/display by using the FanatecSDK and HIDRAW, see the [compatible games list](#list-of-compatible-games).

## Troubleshooting
### After plugging-in/powering-on the device, `lsmod | grep hid_fanatec` returns nothing
* Check if the module is installed `modinfo hid_fanatec`
* Check if the module can be loaded by hand `modprobe hid_fanatec`
* If you see an error like `Required key not available`, you have Secure Boot enabled. Consult your distros docu on how to sign kernel modules or disable Secure Boot.

### Arch/SteamOS: After installing the AUR package, `modinfo hid_fanatec` returns nothing
Make sure the kernel headers that match your kernel version are installed.
E.g., for SteamOS, `sudo pacman -S linux-neptune-611-headers`.

### No FFB, nothing on LEDs/display
Check permissions `ls -l /dev/hidrawXX` (it will show `0660 root:games` plus an ACL, indicated by a trailing `+`). Check the ACL with `getfacl /dev/hidrawXX`; the active user should be listed. If it is not, then check with `udevadm test /dev/hidrawXX` if there are any additional rules overwriting the mode set by the `71-fanatec.rules` file.
Check correct driver module version is loaded: `modinfo hid-fanatec | grep hidraw`.
Check game log `PROTON_LOG=1 WINEDEBUG=+hid,+input,+dinput %command%`, ensure that there is a line called `found 3 TLCs`. If it is not there, then a proton/wine version is used that doesn't support multi TLCs (yet).

### Game hangs/crashes at startup
* Clear enumerated HID devices: `protontricks -c "wine reg delete 'HKLM\System\CurrentControlSet\Enum\HID' /f" <appid>`
* If using separated pedals, 'pump' a pedal (to generate input) during game startup (seen in F1 23, AMS2, ??)

### Large deadzone or chunky input
Check the deadzone/flatness/fuzz settings:
```
evdev-joystick -s /dev/input/by-id/usb-Fanatec*-event-joystick
```
This should output s.t. like `... flatness: 0 (=0.00%), fuzz: 0)` for all axis.
If this is not the case then check that the udev rule works. Execute
```
udevadm test /dev/input/by-id/usb-Fanatec*-event-joystick
```
and see if `/etc/udev/rules.d/71-fanatec.rules` gets called.

### Dirt Rally 2: no FFB with CSL DD / ClubSport DD
Edit `input/devices/device_defines.xml` and add a line like this
```
<device id="{00200EB7-0000-0000-0000-504944564944}" name="ftec_csl_dd_pc" priority="100" type="wheel" />
```
Adjust the `00200EB7` to your PID (first 4 chars).

### ACC: wrong controller mapping (ie pedals show up as wheel input and vice-versa)
Try to delete `My Documents/Assetto Corsa Competizione/Config/controls.json`   
Note: You'll have to re-map all your Buttons afterwards!

### ACE: wrong controller mapping (ie pedals show up as wheel input and vice-versa)
Try to delete `My Documents/ACE/input_devices.inputdeviceconfiguration`   
Note: You'll have to re-map all your Buttons afterwards!

### Automobilista (AMS): standstill force opposite to road/kerb effects with RealFeel
With the RealFeel plugin, the standstill/parking force can point in the opposite direction to AMS's road/kerb/grass effects. This only affects some cars, such as the MINI Safety Car. RealFeel adds its parking term (`Kf * parkingFactor`) after scaling the steering force by `MaxForceAtSteeringRack`. Since `MaxForceAtSteeringRack` is negative for some cars while `Kf` is positive, the parking term gets the opposite sign.

To flip the parking term, edit `RealFeelPlugin.ini` in the Automobilista installation directory and make `Kf` negative in the car's section. For the MINI Safety Car (`[Mini]`):
```ini
[Mini]
Kf=-6000.000000
```

## Contact

If you have an issue, feature request or a general question, feel free to open a ticket on GitHub or reach out on the [PitCrew Discord channel](http://discord.pitcrew.gg/).

## Disclaimer

I am not associated with Endor AG/Fanatec. 
I take absolutely _no_ responsibility for any malfunction of this driver and their consequences. If your device breaks or your hands get ripped off I'm sorry, though. ;)
