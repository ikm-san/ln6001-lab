#!/bin/sh
# Only for an isolated Linux/OpenWrt lab with ip-full, bridge and veth.
# All virtual ports are born in temporary network namespaces.
set -eu
[ "$(id -u)" = 0 ] || { echo 'root required in a disposable lab' >&2; exit 2; }
for tool in ip bridge ping awk; do
    command -v "$tool" >/dev/null 2>&1 || { echo "missing $tool" >&2; exit 2; }
done
s="msw-$$"
c="mleft-$$"
r="mright-$$"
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
for ns in "$s" "$c" "$r"; do
    ip netns add "$ns"
    owned="$ns $owned"
    ip -n "$ns" link set lo up
done
ip -n "$s" link add t1 type veth peer name port1
ip -n "$s" link set t1 netns "$c"
ip -n "$s" link add t2 type veth peer name port2
ip -n "$s" link set t2 netns "$r"
ip -n "$s" link add br-test type bridge vlan_filtering 1 vlan_default_pvid 0
ip -n "$s" link set br-test up
for x in port1 port2; do
    ip -n "$s" link set "$x" master br-test
    ip -n "$s" link set "$x" up
done
br() { ip netns exec "$s" bridge "$@"; }
br vlan add dev port1 vid 20 pvid untagged
br vlan add dev port2 vid 20
ip -n "$c" address add 192.168.20.5/24 dev t1
ip -n "$c" link set t1 up
ip -n "$r" link set t2 up
ip -n "$r" link add link t2 name t2.20 type vlan id 20
ip -n "$r" address add 192.168.20.1/24 dev t2.20
ip -n "$r" link set t2.20 up
case20() {
    ip -n "$c" neigh flush dev t1 >/dev/null
    ip -n "$r" neigh flush dev t2.20 >/dev/null
    br vlan show
    res=$(LC_ALL=C ip netns exec "$c" ping -q -c 2 -W 1 192.168.20.1 2>&1) || :
    hits=$(printf '%s\n' "$res" | awk '/packets transmitted/ {print $4; exit}')
    printf '%s received=%s expected=%s\n' "$1" "$hits" "$2"
    [ "$hits" = "$2" ] || { echo 'unexpected result' >&2; exit 1; }
}
case20 ready 2
br vlan del dev port2 vid 20
case20 trunk_removed 0
br vlan add dev port2 vid 20
case20 trunk_restored 2
br vlan del dev port1 vid 20
br vlan add dev port1 vid 10 pvid untagged
case20 wrong_pvid 0
br vlan del dev port1 vid 10
br vlan add dev port1 vid 20 pvid untagged
case20 restored 2
br vlan add dev port1 vid 20 untagged
case20 no_pvid 0
br vlan add dev port1 vid 20 pvid untagged
case20 restored_pvid 2
br vlan add dev port1 vid 20 pvid
case20 tagged_on_access 0
br vlan add dev port1 vid 20 pvid untagged
case20 both_flags 2
