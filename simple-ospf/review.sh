#!/bin/bash

# check ospf neighbor relationships
vtysh -c 'show ip ospf vrf v1 neighbor'
vtysh -c 'show ip ospf vrf v2 neighbor'

# check ospf routes
vtysh -c 'show ip ospf vrf v1 route'
vtysh -c 'show ip ospf vrf v2 route'

# confirm that the routes are installed into system routing table
ip r show vrf v1
ip r show vrf v2

# ping d2 in vrf v2 from vrf v1
ip vrf exec v1 ping -c1 10.0.3.1

# ping d1 in vrf v1 from vrf v2
ip vrf exec v2 ping -c1 10.0.2.1
