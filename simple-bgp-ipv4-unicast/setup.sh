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

cat <<EOF | vtysh
configure
!
vrf v1
exit-vrf
!
vrf v2
exit-vrf
!
route-map allow-all permit 10
exit
!
router bgp 1001 vrf v1
 neighbor 10.0.4.2 remote-as 1002
 !
 address-family ipv4 unicast
  network 10.0.2.0/24
  neighbor 10.0.4.2 route-map allow-all out
  neighbor 10.0.4.2 route-map allow-all in
 exit-address-family
exit
!
router bgp 1002 vrf v2
 neighbor 10.0.4.1 remote-as 1001
 !
 address-family ipv4 unicast
  network 10.0.3.0/24
  neighbor 10.0.4.1 route-map allow-all out
  neighbor 10.0.4.1 route-map allow-all in
 exit-address-family
exit
!
EOF

