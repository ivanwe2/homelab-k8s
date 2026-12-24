# The `cloud` cluster

Two Arm VMs on Oracle Cloud's free tier, in two availability domains of the Frankfurt region.

| Node | Role | Size |
|---|---|---|
| `cloud-1` | k3s server, runs the workloads | 2 OCPU, 12 GB RAM, 100 GB disk |
| `cloud-2` | k3s agent, tainted `trial=true:NoSchedule` | 2 OCPU, 12 GB RAM, 50 GB disk |

Both: `VM.Standard.A1.Flex`, Ubuntu 24.04 (aarch64), k3s `v1.36.8+k3s1`.

## Way in

Tailscale only. Oracle's network firewall (the security list) allows ICMP and traffic between the two nodes, and no TCP from the internet, SSH included. Tailscale connects outwards, so it needs no open port.

If Tailscale ever breaks: add an ingress rule for TCP 22 from my home's public IP only, log in, fix it, delete the rule.

## Host firewall

Oracle's Ubuntu image ends its `INPUT` and `FORWARD` chains with `REJECT`, which cuts off every pod. Four lines in `/etc/iptables/rules.v4`, each in front of the `REJECT` of its chain, are enough:

```
-A INPUT -i cni0 -j ACCEPT
-A INPUT -s 10.0.0.0/24 -j ACCEPT
-A FORWARD -i cni0 -j ACCEPT
-A FORWARD -o cni0 -j ACCEPT
```

`cni0` is the bridge every pod is attached to, `10.0.0.0/24` the subnet that holds only the two nodes. Apply them before installing Tailscale and k3s. Afterwards, never run `iptables-restore` or `netfilter-persistent save`: both programs manage live rules of their own.

## Files

- `cloud-1.config.yaml.example`, `cloud-2.config.yaml.example`: the k3s configuration, without addresses and token.
- `quotas.txt`: the quota policy that blocks anything outside the free tier.
- `tags.sh`: creates the tags and the `sandbox` compartment.
