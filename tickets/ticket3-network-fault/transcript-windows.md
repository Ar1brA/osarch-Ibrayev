# Windows Diagnostic Transcript — Ticket 3

**Machine:** Windows 11 guest in VirtualBox  
**Interface:** Ethernet  
**IPv4 address:** `10.0.2.5/24`  
**Default gateway:** `10.0.2.1`  
**Final DNS server:** `8.8.8.8`

> This transcript records the Windows commands and results shared during the diagnostic session, in execution order. Long command outputs are summarized in the **Got** column; preserve the original full outputs separately in `evidence/` if your instructor requires raw output files. Do not present this Windows transcript as the Linux transcript.

## Diagnostic table

| Command | Expected | Got | Concluded |
|---|---|---|---|
| `netsh interface show interface` | Ethernet interface enabled and connected | `Ethernet` showed `Admin State: Enabled`, `State: Connected`, `Type: Dedicated` | Network adapter is enabled and connected. |
| `ipconfig /all` | Valid IPv4 address, subnet mask, gateway and DNS configuration | Ethernet: DHCP enabled; IPv4 `10.0.2.5`; mask `255.255.255.0`; gateway `10.0.2.1`; DNS `10.255.255.53` | The VM has an IPv4 configuration and a default gateway. The configured DNS address needs investigation. |
| `ping 127.0.0.1` | Replies from loopback | 4 sent, 4 received, 0% loss | Local TCP/IP loopback test succeeds. |
| `ping 8.8.8.8` | Replies from a public IP address | 4 sent, 4 received, 0% loss | Internet connectivity by IP works. |
| `ping google.com` | Resolve the name and receive replies | `Ping request could not find host google.com` | Name resolution fails. This points to a DNS problem, not a general loss of IP connectivity. |
| `route print` | A default route through the gateway | Active default route: `0.0.0.0/0` via `10.0.2.1`, interface `10.0.2.5` | A default route exists; missing default routing is not the cause. |
| `nslookup google.com` | DNS server responds and resolves the domain | Repeated DNS timeouts; server shown as `UnKnown`, address `10.255.255.53` | The configured DNS server does not answer DNS queries. |
| `ping 10.255.255.53` | Reply if the DNS server is reachable by ICMP | 4 sent, 0 received, 100% loss | The configured DNS server is also unreachable by ICMP. A failed ping alone does not prove DNS service status, so use the DNS query test as well. |
| `nslookup google.com 8.8.8.8` | Explicit query to `8.8.8.8` resolves the domain | Server `dns.google`, address `8.8.8.8`; returned `google.com` addresses including `142.251.143.142` | An alternative DNS server successfully resolves the name. |
| `netsh interface ipv4 show dnsservers` | Identify the configured DNS source and address | Ethernet reported `Statically Configured DNS Servers: 10.255.255.53` | A manual DNS override is configured on Ethernet. |
| `netsh interface ipv4 show config name="Ethernet"` | Show interface IP, gateway and DNS configuration | DHCP enabled; IP `10.0.2.5`; gateway `10.0.2.1`; output also listed DNS `10.255.255.53` under DNS servers configured through DHCP | The output appears inconsistent with the previous command, so the registry was checked to distinguish manual and DHCP DNS values. |
| `reg query "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" /s /v NameServer` | Find manually configured DNS values | Interface `{bfc338c1-de4b-4ebe-8a29-6c6ef481c63e}` had `NameServer = 10.255.255.53`; the other interface had an empty value | The active interface has a manually configured DNS override. |
| `reg query "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" /s /v DhcpNameServer` | Find DNS value received through DHCP | The same interface had `DhcpNameServer = 192.168.0.1` | The DHCP DNS value differs from the manual override. The manual `NameServer` value is the incorrect DNS setting identified in this investigation. |
| `netsh interface ipv4 set dnsservers name="Ethernet" source=static address=8.8.8.8 register=primary validate=no` | Configure a known working DNS server on Ethernet | Command completed without an error message | Replaced the incorrect DNS configuration with the tested public DNS server `8.8.8.8`. This command sets a persistent static DNS configuration. |
| `ipconfig /flushdns` | Clear the local DNS resolver cache | `Successfully flushed the DNS Resolver Cache.` | Cleared cached DNS records before retesting. |
| `nslookup google.com` | Resolve the domain using the newly configured DNS server | Server `dns.google`, address `8.8.8.8`; returned `google.com` addresses including `142.251.143.142` | DNS resolution works with the new configuration. |
| `ping google.com` | Resolve the name and receive replies | Resolved to `142.251.143.142`; 4 sent, 4 received, 0% loss | Domain-name resolution and connectivity by name work after the fix. |
| `ipconfig /all` | Show the updated DNS server while retaining valid IP configuration | Ethernet retained IP `10.0.2.5`, mask `255.255.255.0`, gateway `10.0.2.1`; DNS shown as `8.8.8.8` | The new DNS setting is active; IP and gateway settings remain intact. |
| `shutdown /r /t 0` | Restart Windows to test persistence | Windows restarted; post-restart checks were then performed | Began the required reboot-persistence test. |
| `netsh interface ipv4 show dnsservers` | DNS setting remains after reboot | Ethernet showed `Statically Configured DNS Servers: 8.8.8.8` | The DNS configuration survived the reboot. |
| `ping 10.0.2.1` | Gateway replies after reboot | 4 sent, 4 received, 0% loss | Gateway remains reachable after reboot. |
| `ping 8.8.8.8` | Public IP replies after reboot | 4 sent, 4 received, 0% loss | Internet connectivity by IP remains available after reboot. |
| `nslookup google.com` | DNS resolves the domain after reboot | Server `dns.google`, address `8.8.8.8`; returned Google IPv4 and IPv6 addresses | DNS resolution still works after reboot. |
| `ping google.com` | Resolve the name and receive replies after reboot | Resolved to `173.194.221.102`; 4 sent, 4 received, 0% loss | Internet connectivity by domain name works after reboot. |
| `ipconfig /all` | IP, gateway and DNS remain valid after reboot | Ethernet: DHCP enabled; IP `10.0.2.5`; gateway `10.0.2.1`; DNS `8.8.8.8` | The final network configuration is working after reboot. |

## Root cause

The Ethernet interface had a manually configured DNS server, `10.255.255.53`, which did not answer DNS queries. Direct IP connectivity worked, and an explicit query to `8.8.8.8` successfully resolved `google.com`, isolating the fault to DNS configuration. The manual DNS setting was changed to `8.8.8.8`; name resolution and connectivity were then verified both before and after a Windows restart.

## Final status

- [x] Network adapter enabled and connected
- [x] IPv4 address and default gateway present
- [x] Gateway reachable
- [x] Internet reachable by IP
- [x] DNS resolves domain names
- [x] Internet reachable by domain name
- [x] DNS configuration persists after reboot
