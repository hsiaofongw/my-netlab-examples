#!/bin/bash

# first remove all intfs and vrfs created by setup.sh
ip l del v1
ip l del v2
ip l del va
# ip l del vb is no needed because it's the veth peer of va
ip l del d1
ip l del d2

# then remove the FRR configuration
cat <<EOF | vtysh
configure
!
no vrf v1
no vrf v2
!
no router bgp 1001 vrf v1
no router bgp 1002 vrf v2
no route-map allow-all
!
exit
EOF
