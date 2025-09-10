#!/bin/bash

# show routes in bgp routing table
vtysh -c 'show bgp vrf v1 ipv4 unicast'
vtysh -c 'show bgp vrf v2 ipv4 unicast'

# confirm that the routes are installed into system routing table
ip r show vrf v1 proto bgp
ip r show vrf v2 proto bgp

# check network connectivity
ip vrf exec v1 ping -c1 10.0.3.1
ip vrf exec v2 ping -c1 10.0.2.1
