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

## Usage

The Pi Zero can be configured for a specific wifi network by writing a file called `wpa_supplicant.conf` with wifi credentials to the root of the Raspberry Pi's bootable SD card.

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

The repository includes a bash script `rc.local` that clones this repository and starts the Python script.
It is designed to be copied to the /etc directory of the target Raspberry Pi & executed on boot.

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
