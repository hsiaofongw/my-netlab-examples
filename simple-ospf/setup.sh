#!/bin/bash

# create two vrfs: v1, v2
ip l add v1 type vrf table 101
ip l add v2 type vrf table 102
ip l set v1 up
ip l set v2 up

# create a pair of veth interfaces: va, vb
ip l add va type veth peer name vb
ip l set va master v1
ip l set vb master v2
ip a add 10.0.4.1/24 dev va
ip a add 10.0.4.2/24 dev vb
ip l set va up
ip l set vb up

# ping between va and vb
ip vrf exec v1 ping -c1 10.0.4.2
ip vrf exec v2 ping -c1 10.0.4.1

# now that v1 and v2 have direct connectivity, we can let them peer with each other

# create two dummy interfaces representing the subnets in v1 and v2 being announced
ip l add d1 type dummy
ip l add d2 type dummy
ip l set d1 master v1
ip l set d2 master v2
ip a add 10.0.2.1/24 dev d1
ip a add 10.0.3.1/24 dev d2
ip l set d1 up
ip l set d2 up

# apply FRR ospfv2d configure
cat <<EOF | vtysh
configure
!
vrf v1
exit-vrf
!
vrf v2
exit-vrf
!
router ospf vrf v1
  ospf router-id 0.0.0.1
  neighbor 10.0.4.2
exit
!
router ospf vrf v2
  ospf router-id 0.0.0.2
  neighbor 10.0.4.1
exit
!
interface va vrf v1
  ip ospf network point-to-multipoint
  ip ospf area 0.0.0.0
exit
!
interface vb vrf v2
  ip ospf network point-to-multipoint
  ip ospf area 0.0.0.0
exit
!
interface d1 vrf v1
  ip ospf area 0.0.0.0
  ip ospf passive
exit
!
interface d2 vrf v2
  ip ospf area 0.0.0.0
  ip ospf passive
exit
exit
EOF
