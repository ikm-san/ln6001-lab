#!/bin/sh
# Read locally. Print fixed labels and state only. No DNS, ping or config writes.
LC_ALL=C
export LC_ALL
for cmd in ifstatus jsonfilter ip awk; do
    command -v "$cmd" >/dev/null 2>&1 || { echo 'requirements=missing'; exit 2; }
done
for net in lan wan wan6; do
    state=$(ifstatus "$net" 2>/dev/null | jsonfilter -e '@.up' 2>/dev/null)
    case "$state" in
        true) result=up ;;
        false) result=down ;;
        *) result=unknown ;;
    esac
    printf '%s=%s\n' "$net" "$result"
done
for af in 4 6; do
    rows=$(ip "-$af" route show table main 2>/dev/null)
    if [ "$?" -ne 0 ]; then
        result=unknown
    else
        result=$(printf '%s\n' "$rows" | awk '$1=="default"{n++}END{print n+0}')
    fi
    printf 'main_default_v%s=%s\n' "$af" "$result"
done
for svc in dnsmasq odhcpd; do
    if [ ! -x "/etc/init.d/$svc" ]; then
        result=missing
    elif "/etc/init.d/$svc" status >/dev/null 2>&1; then
        result=running
    else
        result=check
    fi
    printf '%s=%s\n' "$svc" "$result"
done
