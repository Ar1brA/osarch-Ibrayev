# How I found and fixed the issue (Linux / Ubuntu)

I started by checking the network from the bottom up. First, I ran `ip link` and `ip addr` to verify the adapter and IP configuration. Both looked fine: the `enp0s3` interface was `UP` and had received a dynamic IP address (`10.0.2.15/24`) from DHCP.

Next, I checked the routing table with `ip route` and noticed there was no default route—only the local subnet (`10.0.2.0/24`) and `10.0.2.3`. I pinged the gateway (`10.0.2.2`) to verify local connectivity; after a quick typo (`ping -c 10.0.2.2`), `ping -c 4 10.0.2.2` succeeded with `0% packet loss` (avg `1.131 ms`). However, `ping -c 4 8.8.8.8` failed with `Network is unreachable`, confirming that traffic could not leave the local network.

To prove that the missing default route was the cause, I added it temporarily with `sudo ip route add default via 10.0.2.2 dev enp0s3`. Right after that, both `ping -c 4 8.8.8.8` and `ping -c 4 google.com` worked with `0% packet loss`, which also ruled out any DNS issues.

To make the fix permanent, I checked `/etc/netplan/` and inspected `00-installer-config.yaml`. Inside, I found the root cause: `dhcp4-overrides: use-routes: false`, which told the system to ignore routes provided by DHCP. I opened the file with `nano` (accidentally opening a blank `00-install-config.yaml` first due to a typo), removed those two lines so only `dhcp4: true` remained, saved the file, and ran `sudo netplan apply`.

Finally, I rebooted the VM with `sudo reboot` and tested connectivity again. The gateway (`10.0.2.2`), external IP (`8.8.8.8`), and domain name (`google.com`) all replied with `0% packet loss`, confirming that the fix persists after a restart.
