# Bridger Bowl Blinker

![Bridger Bowl Blinker showing new snow](blinker.gif)

The Bridger Bowl Blinker is a standalone device built on the [Raspberry Pi Zero W](https://www.raspberrypi.com/products/raspberry-pi-zero-w/) that displays animations on an [LED grid](https://learn.adafruit.com/adafruit-charlieplex-bonnet/overview) when certain weather conditions are met at [Bridger Bowl](https://bridgerbowl.com/weather/history-tables).

If there's new snow at the top of Bridger lift, the whole display pulses blue, with dark "snowflake" pixels falling through it. Each flake is 1 inch of new snow (rounded up).

If there's no new snow but there are wind gusts at Alpine, bright pixels blow sideways across a dark display. Each pixel is 2 mph of gusts.

If there's no new snow & gusts are under 2 mph, the display is dark.

A single lit pixel in the corner means something went wrong. Unplug it & plug it back in.

## Parts

- [Raspberry Pi Zero WH](https://www.adafruit.com/product/3708). The "H" means the header pins are already soldered on. If Adafruit is out, try [Vilros](https://vilros.com/products/raspberry-pi-zero-wh-board-only).
- [Adafruit 16x8 CharliePlex Bonnet, blue](https://www.adafruit.com/product/3467). It pushes onto the header pins.
- [5V 2.5A micro USB power supply](https://www.pishop.us/product/wall-adapter-power-supply-micro-usb-2-4a-5-25v/)
- [microSD card](https://www.pishop.us/product/microsd-card-32-gb-class-10-blank/), 8 GB or larger
- [Flirc Pi Zero case](https://www.pishop.us/product/flirc-raspberry-pi-zero-case/). Use the top with the opening for the header pins.

No soldering needed.

## Connecting to Wi-Fi

1. Plug in the Blinker & wait a couple of minutes.
2. On your phone, join the Wi-Fi network named `blinker-` & a number.
3. A setup page should open by itself. If it doesn't, go to http://10.41.0.1 in a browser.
4. Pick your Wi-Fi network & enter its password.

The `blinker-` network goes away once it's connected, & the display starts a minute or two later. If you move it or change your Wi-Fi, the `blinker-` network comes back so you can do this again.

The Pi Zero W only works with 2.4 GHz Wi-Fi.

## Building one

Wi-Fi setup is handled by [Comitup](https://davesteele.github.io/comitup/).

1. Write the "Comitup Lite 32 bit" [image](https://davesteele.github.io/comitup/latest/comitup32-lite-img-latest.html) to the SD card. 64-bit images don't work on a Pi Zero W.
2. Put the card in the Pi, plug it in & connect it to your Wi-Fi as described above. The network is named `comitup-` & a number until setup is done.
3. Log in with `ssh comitup@comitup-NUMBER.local`. The password is `comitup`.
4. Run the setup script. It asks for a new password & takes a while on a Pi Zero.

```
curl -fsSLO https://raw.githubusercontent.com/rphv/bbb/main/setup.sh
sudo sh setup.sh
sudo reboot
```

Before giving it to someone, remove your Wi-Fi network from it. `sudo nmcli connection show` lists the names:

```
sudo nmcli connection delete "your_network_name"
```

### Networks with a username & password

The setup page can't connect to networks that need a username (e.g., university wifi). Connect the Blinker to a different network first, log in with SSH & add the network:

```
sudo nmcli connection add type wifi con-name your_network_name ssid your_network_name \
    wifi-sec.key-mgmt wpa-eap 802-1x.eap peap 802-1x.phase2-auth mschapv2 \
    802-1x.identity your_username 802-1x.password your_password
```

## Older Blinkers

Blinkers that weren't built with `setup.sh` get their wifi settings from a file called `wpa_supplicant.conf` in the root of the SD card.

#### wpa_supplicant.conf
```
country=US
ctrl_interface=DIR=/var/run/wpa_supplicant GROUP=netdev
update_config=1

network={
    ssid="your_network_name"
    psk="your_password"
    key_mgmt=WPA-PSK
}
```

If your network requires a username & password (e.g., for a university wifi network), use the following in wpa_supplicant.conf:

```
country=US
ctrl_interface=DIR=/var/run/wpa_supplicant GROUP=netdev
update_config=1

network={
    ssid="your_network_name"
    scan_ssid=1
    key_mgmt=WPA-EAP
    identity="your_username"
    password="your_password"
    eap=PEAP
    phase1="peaplabel=0"
    phase2="auth=MSCHAPV2"
}
```

Replace `your_network_name` and `your_username` / `your_password` with the network SSID and username/password of your wifi network.

## Implementation

`setup.sh` copies `rc.local` to the /etc directory of the Raspberry Pi. On every boot, `rc.local` waits for the network, clones this repository & starts the Python script.

On start, Bridger Bowl's graphql endpoint is queried for new snow at the `bridger` station. If there isn't any, it's queried for wind gusts at the `alpine` station.

The endpoint is queried at a configurable interval (default 10 min) to refresh the weather data. If an endpoint request fails, it will be retried up to MAX_RETRIES with an exponential backoff.

Valid values for Bridger Bowl weather stations include:

- alpine
- base
- bridger
- midway
- ridge
- schlasmans
- cabin
- snowflake
- deerpark

Not all stations record all weather attributes.

A rotating log `bbb.log` is written to the home directory.

## Variations

An implementation for a [BlinkStick](https://www.blinkstick.com/) can be found on the branch `blinkstick_driver`.
