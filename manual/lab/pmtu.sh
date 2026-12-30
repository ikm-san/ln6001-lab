#!/bin/sh
# Run only in a disposable Linux/OpenWrt lab with ip-full and iputils.
# No host routes, physical links or host sysctl settings are changed.
set -eu
export LC_ALL=C
[ "$(id -u)" = 0 ] || { echo 'root required in a disposable lab' >&2; exit 2; }
for tool in ip sysctl grep awk; do
    command -v "$tool" >/dev/null 2>&1 || { echo "missing $tool" >&2; exit 2; }
done
p=/usr/bin/ping
[ -x "$p" ] && "$p" -V 2>&1 | grep -q iputils ||
    { echo 'iputils ping required in /usr/bin' >&2; exit 2; }
a=mt-src-$$
b=mt-hop-$$
c=mt-dst-$$
owned=''
watchers=''
work=''
trace=${TRACE:-0}
cleanup() {
    status=$?
    trap - EXIT
    trap '' HUP INT TERM
    set +e
    for pid in $watchers; do
        kill -TERM "$pid" 2>/dev/null
        wait "$pid" 2>/dev/null
    done
    if [ -n "$work" ]; then
        rm -f "$work/src" "$work/left" "$work/notify" || status=1
        rmdir "$work" || status=1
    fi
    for ns in $owned; do
        if ! ip netns del "$ns"; then
            printf 'cleanup required: %s\n' "$ns" >&2
            status=1
        fi
    done
    exit "$status"
}
trap cleanup EXIT
trap 'exit 130' HUP INT TERM
if [ "$trace" = 1 ]; then
    command -v tcpdump >/dev/null || { echo 'tcpdump required' >&2; exit 2; }
    work=$(mktemp -d /tmp/pmtu.XXXXXX)
fi
for net in "$a" "$b" "$c"; do
    ip netns add "$net"
    owned="$net $owned"
    ip -n "$net" link set lo up
done
ip -n "$b" link add left type veth peer name src
ip -n "$b" link set src netns "$a"
ip -n "$b" link add right type veth peer name dst
ip -n "$b" link set dst netns "$c"
ip -n "$a" addr add 10.8.71.2/24 dev src
ip -n "$a" link set src mtu 1500 up
ip -n "$b" addr add 10.8.71.1/24 dev left
ip -n "$b" link set left mtu 1500 up
ip -n "$b" addr add 10.8.72.1/24 dev right
ip -n "$b" link set right mtu 1500 up
ip -n "$c" addr add 10.8.72.2/24 dev dst
ip -n "$c" link set dst mtu 1500 up
ip -n "$a" route add 10.8.72.0/24 via 10.8.71.1
ip -n "$c" route add 10.8.71.0/24 via 10.8.72.1
ip netns exec "$b" sysctl -q -w net.ipv4.ip_forward=1
capture() {
    ip netns exec "$1" tcpdump -n -p -l -i "$2" "$4" >/dev/null 2>"$work/$3" &
    watchers="$! $watchers"
}
verify_count() {
    count=$(awk '/^[0-9]+ packets? captured/{print $1}' "$work/$1")
    drops=$(awk '/^[0-9]+ packets? dropped by kernel/{print $1}' "$work/$1")
    if [ "$drops" != 0 ] || [ "$count" != "$2" ]; then
        printf 'capture invalid: %s count=%s drops=%s\n' "$1" "$count" "$drops" >&2
        return 1
    fi
    printf '%s=%s ' "$1" "$count"
}
probe() {
    if [ "$trace" = 1 ]; then
        capture "$a" src src 'icmp and icmp[0] = 8'
        capture "$b" left left 'icmp and icmp[0] = 8'
        capture "$a" src notify 'icmp and icmp[0] = 3 and icmp[1] = 4'
        sleep 1
        for log in src left notify; do
            grep -q 'listening on ' "$work/$log" ||
                { echo 'capture failed to start' >&2; return 1; }
        done
    fi
    rc=0
    out=$(ip netns exec "$a" "$p" -4 -n -M do -c 1 -W 1 -s "$1" 10.8.72.2 2>&1) || rc=$?
    if [ "$trace" = 1 ]; then
        sleep 1
        for pid in $watchers; do kill -INT "$pid"; done
        failed=0
        for pid in $watchers; do wait "$pid" || failed=1; done
        watchers=''
        [ "$failed" = 0 ] || { echo 'capture failed' >&2; return 1; }
        case "$2" in cached1400) req=0 ;; *) req=1 ;; esac
        case "$2" in mtu1400) note=1 ;; *) note=0 ;; esac
        verify_count src "$req"
        verify_count left "$req"
        verify_count notify "$note"
    fi
    if [ "$rc" = 0 ]; then result=reply
    elif printf '%s\n' "$out" | grep -Eqi 'Frag needed.*mtu[ =]+1400'; then result=mtu1400
    elif printf '%s\n' "$out" | grep -q 'Message too large' &&
         ip -n "$a" route get 10.8.72.2 | grep -q 'mtu 1400'; then result=cached1400
    else printf '%s\n' "$out" >&2; return 1
    fi
    printf 'payload=%s packet=%s result=%s\n' "$1" "$(($1+28))" "$result"
    [ "$result" = "$2" ] || { echo 'unexpected result' >&2; return 1; }
}
initial=$(ip -n "$a" -4 route get 10.8.72.2)
case "$initial" in *"mtu 1400"*) echo 'MTU already cached' >&2; exit 1;; esac
echo 'forwarding link MTU 1500'
probe 1472 reply
ip -n "$b" link set right mtu 1400
echo 'forwarding link MTU 1400'
probe 1372 reply
probe 1373 mtu1400
ip -n "$a" route get 10.8.72.2 | grep -q 'mtu 1400'
probe 1373 cached1400
probe 1372 reply
ip -n "$b" link set right mtu 1500
ip -n "$a" route flush cache
echo 'forwarding link MTU 1500, source cache flushed'
probe 1472 reply
