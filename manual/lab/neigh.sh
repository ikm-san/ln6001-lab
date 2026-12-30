#!/bin/sh
# Compare the ARP table of a client and the FDB on a virtual switch.
# Only for disposable Linux/OpenWrt environments with ip-full and bridge.
set -eu
[ "$(id -u)" = 0 ] || { echo 'root required in a disposable lab' >&2; exit 2; }
for tool in ip bridge ping awk; do
    command -v "$tool" >/dev/null 2>&1 || { echo "missing $tool" >&2; exit 2; }
done
a=mac-left-$$
b=mac-bridge-$$
c=mac-right-$$
owned=''
cleanup() {
    status=$?
    trap - EXIT
    trap '' HUP INT TERM
    set +e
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
for ns in "$a" "$b" "$c"; do
    ip netns add "$ns"
    owned="$ns $owned"
    ip -n "$ns" link set lo up
done
ip -n "$b" link add desk type veth peer name left
ip -n "$b" link add nas type veth peer name right
ip -n "$b" link set desk netns "$a"
ip -n "$b" link set nas netns "$c"
ip -n "$b" link add sw type bridge
ip -n "$b" link set sw up
for port in left right; do
    ip -n "$b" link set "$port" master sw
    ip -n "$b" link set "$port" up
done
ip -n "$a" address add 192.168.55.10/24 dev desk
ip -n "$c" address add 192.168.55.30/24 dev nas
ip -n "$a" link set desk addrgenmode none
ip -n "$c" link set nas addrgenmode none
ip -n "$a" link set desk up
ip -n "$c" link set nas up
br() { ip netns exec "$b" bridge "$@"; }
probe() { ip netns exec "$a" ping -c 1 -W 1 192.168.55.30 >/dev/null; }
probe
br -d link show dev right | grep -q ' flood on' || { echo 'missing bridge detail' >&2; exit 1; }
target=$(ip -n "$c" -o link show nas | awk '{for(i=1;i<=NF;i++)if($i=="link/ether")print $(i+1)}')
[ -n "$target" ]
measure() {
    entries=$(ip -n "$a" -4 neigh show to 192.168.55.30 dev desk)
    arp=$(printf '%s\n' "$entries" | awk -v k="$target" '$0~k{n++}END{print n+0}')
    entries=$(br fdb show brport right)
    fdb=$(printf '%s\n' "$entries" | awk -v k="$target" '$1==k && !/permanent|static/{n++}END{print n+0}')
    printf '%s arp=%s fdb=%s\n' "$1" "$arp" "$fdb"
    [ "$arp/$fdb" = "$2" ] || { echo 'unexpected table contents' >&2; return 1; }
}
measure after-ping 1/1
ip -n "$a" neigh del 192.168.55.30 dev desk
measure arp-only-deleted 0/1
probe
measure arp-relearned 1/1
br fdb del "$target" dev right master
measure fdb-only-deleted 1/0
probe
measure fdb-relearned 1/1
