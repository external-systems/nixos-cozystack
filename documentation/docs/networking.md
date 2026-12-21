# Networking

## Who owns what

| Variant | Pod network | Services | LoadBalancer addresses | Tenant isolation |
|---|---|---|---|---|
| hosted | the cluster's own CNI | the cluster's | the cluster's | Cilium policies, if Cilium is the CNI |
| `isp-full-generic` | Kube-OVN, Geneve overlay, one shared pod pool | Cilium, chained, replaces kube-proxy | MetalLB with FRR-K8s | Cilium policies |
| `isp-slim-generic` | Cilium (VXLAN by default) | Cilium | Cilium L2 announcements | Cilium policies |

Read from the source at v1.8.0; the full variant's row is also what the
run showed.

## Facts from the runs

`isp-hosted-slim` on a Cilium with native routing, dual-stack:

- Each tenant got 12 `CiliumNetworkPolicy` objects and two clusterwide
  ones.
- A tenant reaches itself; two tenants do not reach each other; a
  parent reaches its child, not the other way.
- Cozystack's tenant policy allows ingress from outside the cluster. On
  a network where pod addresses are reachable from outside, only a
  clusterwide deny of `world` closes that.

`isp-full-generic`:

- The same tenant isolation holds over Kube-OVN.
- Pod MTU is 1400 on a 1500 link. IPv4 only: cozystack passes no IPv6
  ranges and runs Cilium with IPv6 off.
- A machine outside the cluster has no route to a pod address. Pods are
  reached through Services.
- A private network (`VirtualPrivateCloud`) becomes a Kube-OVN VPC and
  subnet; a virtual machine got a second interface in it.

## BGP and the edge

How cozystack uses FRR: only through MetalLB. Its MetalLB chart turns
FRR-K8s on, a DaemonSet in the host network of every node with its own
`zebra` and `bgpd`. That `bgpd` never listens; it only dials out.
MetalLB writes one `FRRConfiguration` per node from the `BGPPeer` and
`BGPAdvertisement` objects. Cozystack creates no pool, peer or
advertisement itself.

So BGP is declarative already: a module or service renders those
objects.

Proven on 2026-12-20, one upstream router, two nodes:

| Case | Result |
|---|---|
| Every node peers with the upstream | two equal-cost paths per address; TCP and UDP reach both nodes |
| Only an edge node peers with the upstream | works through the edge node; a Service with `externalTrafficPolicy: Local` whose pods are on other nodes is not reachable |
| A host FRR on a node, beside FRR-K8s | both run; the host `bgpd` owns port 179 |
| That host FRR and MetalLB both peer with one upstream from one node | only one session comes up: a peer holds one session per address |
| Every node's MetalLB peers with the host FRR on the edge node, which speaks upstream | works, also for `Local` Services on other nodes, client address kept; the edge node's own MetalLB routes are not taken (their next hop is the node itself) |
| A hand-written `FRRConfiguration` with `toReceive` | the node learns exactly the allowed prefix |
| ICMP echo to a LoadBalancer address | no answer, in every case |

Not proven: an upstream on another network, two edge nodes, BFD.

## IPv6 and the full variant

`isp-full-generic` is IPv4 only, so a Service there never gets an IPv6
address. Proven on 2026-12-20, as a recipe outside the module:

- A NAT64 translator on each node (Jool in its own network namespace,
  or tayga) maps a public IPv6 block onto the private IPv4 LoadBalancer
  addresses. TCP and UDP worked.
- The block can float: every node announced it over BGP and the router
  used all paths.
- **The client's address is lost.** The Service sees the translator.

A workload that needs the real client address over IPv6 needs a
dual-stack cluster, which means a hosted variant on the user's own CNI
([design](design.md)).

## Limits to know

- **No per-node pod block with Kube-OVN.** Designs that route a block
  per node (cloud route tables, direct node routes) do not fit the full
  variant. Kube-OVN's only form without encapsulation is VLAN underlay,
  not tried here.
- **No Cilium Cluster Mesh wiring** in any variant. On a hosted variant
  the mesh is the cluster operator's own business.
- **Encapsulation cost depends on the NIC.** On virtual NICs of a cloud
  it can be large; on bare-metal NICs with tunnel offload it is expected
  to be small. Not measured here.
