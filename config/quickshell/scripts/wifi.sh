#!/bin/sh
SSID=$(ifconfig | grep 'ssid' | grep -o '".*"' | sed 's/"//g')

# if $SSID is empty, then..
if [ -z "$SSID" ]; then
	echo 'disconnected'
else
	echo $SSID
fi
