#!/bin/sh
#
# setup.sh
#
# Turns a fresh Comitup Lite SD card into a Bridger Bowl Blinker.
# Run it once on the Pi: sudo sh setup.sh

set -e

# the image comes with a password that anyone can look up
echo "Choose a new password for the comitup user"
passwd comitup

# weather readings are requested in Bridger Bowl's local time
timedatectl set-timezone America/Denver

# the LED display is an I2C device
raspi-config nonint do_i2c 0

apt-get update
apt-get install -y git python3-pip python3-pil
pip3 install --break-system-packages adafruit-circuitpython-is31fl3731

# the user that rc.local & bbb.py expect
id bbb > /dev/null 2>&1 || useradd --create-home --groups i2c,gpio bbb

# name of the setup hotspot, <nnn> becomes a number unique to this Pi
sed -i 's/^#* *ap_name:.*/ap_name: blinker-<nnn>/' /etc/comitup.conf

curl -fsSL -o /etc/rc.local https://raw.githubusercontent.com/rphv/bbb/main/rc.local
chmod +x /etc/rc.local

echo "All set. Restart with: sudo reboot"
