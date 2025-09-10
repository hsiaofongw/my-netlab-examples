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
interface va
  no ip ospf area 0.0.0.0
  no ip ospf network point-to-multipoint
exit
!
interface vb
  no ip ospf area 0.0.0.0
  no ip ospf network point-to-multipoint
exit
!
interface d1
  no ip ospf area 0.0.0.0
  no ip ospf passive
exit
!
interface d2
  no ip ospf area 0.0.0.0
  no ip ospf passive
exit
!
no router ospf vrf v1
no router ospf vrf v2
!
exit
EOF
