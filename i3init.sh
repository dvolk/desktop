setxkbmap -option caps:none
xmodmap -e "keycode 66 = Print" # rebind caps lock to printstr

xrandr --output HDMI-A-1 --mode 1920x1080 --rate 60 # depends which gpu i have plugged in
xrandr --output HDMI-A-0 --mode 1920x1080 --rate 60

# for playing i-war
# xrandr --output HDMI-A-0 --set "scaling mode" "Full aspect"

# alternative for caffeine
# xset s off
# xset -dpms

xsetroot -bg black -fg steelblue -mod 3 3
# or to set an image bg
# feh --bg-center /path/to/image.png

# common utils
nohup pnmixer &
nohup obs &
nohup nm-applet &
nohup caffeine-indicator &

# music/audiobook/radio
# nohup stuff/code/pyplay/env/bin/python stuff/code/pyplay/main.py  &
# nohup python stuff/code/pymeu/main.py stuff/code/pymeu/BBC-Radio-HLS.m3u &

# for those deep greys
xgamma -g 1.2

# LM Studio req (probably)
sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0

sudo apt update
sudo apt upgrade
sudo snap refresh
