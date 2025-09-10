# Simple OSPF Example

This example demonstrates a basic OSPF dynamic routing configuration using Linux VRFs (Virtual Routing and Forwarding) and FRR (Free Range Routing).

## Network Topology

The example creates a simple two-router OSPF network with the following topology:

```
┌─────────────────┐    ┌─────────────────┐
│      VRF v1     │    │      VRF v2     │
│                 │    │                 │
│  ┌───────────┐  │    │  ┌───────────┐  │
│  │ d1(dummy) │  │    │  │ d2(dummy) │  │
│  │10.0.2.1/24│  │    │  │10.0.3.1/24│  │
│  └───────────┘  │    │  └───────────┘  │
│                 │    │                 │
│  ┌───────────┐  │    │  ┌───────────┐  │
│  │ va(veth)  │  │    │  │ vb(veth)  │  │
│  │10.0.4.1/24│  │    │  │10.0.4.2/24│  │
│  └───────────┘  │    │  └───────────┘  │
│       │         │    │       │         │
└───────┼─────────┘    └───────┼─────────┘
        │                      │
        └────── veth pair ─────┘
```

## IP Addressing and Subnets

| Component | Interface | IP Address | Subnet (CIDR) | VRF |
|-----------|-----------|------------|---------------|-----|
| Router 1 | va | 10.0.4.1 | 10.0.4.0/24 | v1 |
| Router 2 | vb | 10.0.4.2 | 10.0.4.0/24 | v2 |
| Router 1 | d1 | 10.0.2.1 | 10.0.2.0/24 | v1 |
| Router 2 | d2 | 10.0.3.1 | 10.0.3.0/24 | v2 |

### Network Segments:
- **10.0.4.0/24**: Point-to-point link between the two OSPF routers
- **10.0.2.0/24**: Subnet advertised by Router 1 (VRF v1)
- **10.0.3.0/24**: Subnet advertised by Router 2 (VRF v2)

## Usage

### Setup
```bash
sudo ./setup.sh
```

### Review Configuration
```bash
sudo ./review.sh
```

### Cleanup
```bash
sudo ./cleanup.sh
```

## Verification

After running the setup, you can verify the configuration:

```bash
# Check OSPF neighbors
vtysh -c 'show ip ospf vrf v1 neighbor'
vtysh -c 'show ip ospf vrf v2 neighbor'

# Check OSPF routes
vtysh -c 'show ip ospf vrf v1 route'
vtysh -c 'show ip ospf vrf v2 route'

# Check kernel routing tables
ip r show vrf v1
ip r show vrf v2

# Test connectivity
ip vrf exec v1 ping -c1 10.0.3.1
ip vrf exec v2 ping -c1 10.0.2.1
```

## Prerequisites

- Linux kernel with VRF support
- FRR (Free Range Routing) installed and running
- Root privileges for network configuration
