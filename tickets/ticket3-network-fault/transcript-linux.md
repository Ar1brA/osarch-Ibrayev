| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `ping -c 4 8.8.8.8 \| tee linux-before-fault.txt` | 4 replies from `8.8.8.8` before fault | 4/4 received, `0% packet loss`, avg `114.582 ms` ([evidence/linux-before-fault.txt](evidence/linux-before-fault.txt)) | Baseline confirmed: internet worked before the fault script ran |
| `ip addr` | Valid IP address and mask in NAT subnet (`10.0.2.x/24`) | `enp0s3` is `state UP`, `inet 10.0.2.15/24`, `dynamic` ([evidence/linux-addr.txt](evidence/linux-addr.txt)) | Layer 2 is fine: interface got an IP and mask from DHCP |
| `ip link` | Interface `enp0s3` in `UP` state | `enp0s3`: `<BROADCAST,MULTICAST,UP,LOWER_UP> state UP` | Layer 1 is fine: virtual network adapter is up and linked |
| `ip route \| tee linux-route.txt` | `default via 10.0.2.2 dev enp0s3` | Only `10.0.2.0/24` and `10.0.2.3`; no `default` route | Missing default route: packets cannot leave the local subnet |
| `ping -c 10.0.2.2 \| tee linux-ping-gw.txt` | 4 replies from gateway `10.0.2.2` | `ping: invalid argument: '10.0.2.2'` | Dead end / typo: forgot the packet count (`4`) after `-c` |
| `ping -c 4 10.0.2.2 \| tee linux-ping-gw.txt` | 4 replies from gateway `10.0.2.2` | 4/4 received, `0% packet loss`, avg `1.131 ms` | Gateway is reachable; layers 1–3 on the local subnet work |
| `ping -c 4 8.8.8.8 \| tee linux-ping-ip-before.txt` | 4 replies from `8.8.8.8` | `ping: connect: Network is unreachable` (`evidence/linux-ping-ip-before.txt` is empty because `\|` did not capture `stderr`) | Confirmed: traffic cannot reach the internet without a default route |
| `sudo ip route add default via 10.0.2.2 dev enp0s3` | Default route added temporarily | Command succeeded with no errors | Temporary fix applied in memory to test the hypothesis |
| `ping -c 4 8.8.8.8 \| tee linux-ping-ip-tempfix.txt` | 4 replies from `8.8.8.8` | 4/4 received, `0% packet loss`, avg `102.952 ms` ([evidence/linux-ping-ip-tempfix.txt](evidence/linux-ping-ip-tempfix.txt)) | Hypothesis confirmed: missing default route was causing the outage |
| `ping -c 4 google.com \| tee linux-ping-dns-tempfix.txt` | Name resolves and replies received | Resolved to `173.194.220.100`, 4/4 received, `0% packet loss`, avg `95.924 ms` ([evidence/linux-ping-dns-tempfix.txt](evidence/linux-ping-dns-tempfix.txt)) | DNS works properly; no fault in name resolution |
| `ls -la /etc/netplan` | List netplan YAML config files | `00-installer-config.yaml` (114 bytes, modified Dec 18 07:13) | Located active network configuration file |
| `sudo cat /etc/netplan/*.yaml \| tee linux-netplan-before.txt` | Clean `dhcp4: true` configuration | Contained `dhcp4-overrides: use-routes: false` ([evidence/linux-netplan-before.txt](evidence/linux-netplan-before.txt)) | Root cause found: DHCP was configured to ignore routes from the server |
| `sudo nano /etc/netplan/00-install-config.yaml` | Open existing netplan config | Opened empty `[ New File ]` | Dead end / typo: missed `er` in `00-installer-config.yaml`; exited with `Ctrl+X` without saving |
| `sudo nano /etc/netplan/00-installer-config.yaml` | Edit existing netplan config | Removed `dhcp4-overrides:` and `use-routes: false`; left only `dhcp4: true` ([evidence/linux-netplan-after.txt](evidence/linux-netplan-after.txt)) | Permanent fix written to config file |
| `sudo netplan apply` | Apply updated network config without errors | Succeeded with no errors | Config applied |
| `sudo reboot` | VM restarts cleanly | Rebooted and logged back in | Testing persistence after reboot |
| `ping -c 4 10.0.2.2 \| tee linux-ping-gw-after-reboot.txt` | 4 replies from gateway `10.0.2.2` | 4/4 received, `0% packet loss`, avg `1.111 ms` ([evidence/linux-ping-gw-after-reboot.txt](evidence/linux-ping-gw-after-reboot.txt)) | Gateway still reachable after reboot |
| `ping -c 4 8.8.8.8` | 4 replies from `8.8.8.8` | 4/4 received, `0% packet loss`, avg `88.500 ms` ([evidence/linux-ping-gw.txt](evidence/linux-ping-gw.txt)) | Internet reachable by IP after reboot |
| `ping -c 4 google.com \| tee linux-ping-dns-after-reboot.txt` | Name resolves and replies received | Resolved to `173.194.220.113`, 4/4 received, `0% packet loss`, avg `112.410 ms` ([evidence/linux-ping-dns-after-reboot.txt](evidence/linux-ping-dns-after-reboot.txt)) | DNS and full internet access persist after reboot |
```[cite: 6, 7, 8, 9, 11, 12, 14, 15, 16, 17, 18, 19, 20]
