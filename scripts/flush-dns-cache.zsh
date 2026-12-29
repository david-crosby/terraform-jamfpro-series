#!/bin/zsh

# Clears stale DNS entries after VPN or network changes without needing a restart
dscacheutil -flushcache
killall -HUP mDNSResponder
