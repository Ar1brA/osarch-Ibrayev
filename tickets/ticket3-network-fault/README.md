# Ticket 3 — The intern cannot see the shared folder

## Pair work

- **Linux (Ubuntu):** Arman
- **Windows:** Mikhail

## 1. What was asked

> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed

Madina said that the internet was broken, but her own machine worked fine. This suggested that the office network itself was healthy. Since the connection had worked on Friday, the problem was likely caused by a local configuration change on the new computers.

The task was to identify and fix the local network fault on both the Ubuntu and Windows VMs, restore internet connectivity and DNS resolution, and verify that both fixes survived a reboot.

## 3. What I did

### Linux (Ubuntu) — Arman

See [`transcript-linux.md`](transcript-linux.md).

I checked the network from the lower layers upward. With `ip link` and `ip addr`, I confirmed that `enp0s3` was up and had a valid DHCP address (`10.0.2.15/24`). The `ip route` output showed that the default route was missing, although the gateway (`10.0.2.2`) responded to ping. Pinging `8.8.8.8` returned `Network is unreachable`.

To test the suspected cause, I temporarily added a default route with:

```bash
sudo ip route add default via 10.0.2.2 dev enp0s3
```

After that, both `8.8.8.8` and `google.com` responded normally. I then inspected `/etc/netplan/00-installer-config.yaml` and found the root cause: `dhcp4-overrides: use-routes: false`, which instructed Ubuntu to ignore routes received from DHCP. I removed those settings, left `dhcp4: true`, applied the configuration with `sudo netplan apply`, and rebooted the VM. After reboot, the gateway, `8.8.8.8`, and `google.com` all responded with `0% packet loss`.

### Windows — [Add partner's name]

See [`transcript-windows.md`](transcript-windows.md).

I checked the Windows VM's network interface, IP configuration, routing table, and connectivity. The Ethernet adapter was enabled and connected, it had the address `10.0.2.5`, and it could reach both the gateway (`10.0.2.1`) and the public IP address `8.8.8.8`. However, `ping google.com` failed, and `nslookup google.com` timed out.

The DNS configuration showed that the active interface was using the manually configured DNS server `10.255.255.53`. That server was unreachable. A direct lookup using `8.8.8.8` succeeded, confirming that DNS resolution worked through an alternative server. I changed the Ethernet interface's DNS server to `8.8.8.8` and flushed the DNS cache. After the change, `nslookup google.com` and `ping google.com` succeeded. I rebooted the VM and repeated the checks; the DNS setting remained in place and name resolution continued to work.

### Terminal comparison

Bash was convenient on Ubuntu because it supports tools such as `ip`, `tee`, and Netplan's configuration workflow. CMD was convenient on Windows because the built-in networking utilities used for this diagnosis, including `ipconfig`, `ping`, `nslookup`, and `netsh`, were available directly there.

## 4. Evidence

### Linux (Ubuntu)

- `evidence/linux-before-fault.txt` — confirms that `8.8.8.8` was reachable before the fault script ran (`0% packet loss`).
- `evidence/linux-addr.txt` — confirms that `enp0s3` was up and received `10.0.2.15/24` through DHCP.
- `evidence/linux-ping-ip-tempfix.txt` — confirms that `8.8.8.8` became reachable after temporarily adding the default route.
- `evidence/linux-ping-dns-tempfix.txt` — confirms that `google.com` resolved and replied after the temporary route fix.
- `evidence/linux-netplan-before.txt` — shows the faulty `dhcp4-overrides: use-routes: false` setting.
- `evidence/linux-netplan-after.txt` — shows the corrected Netplan configuration with `dhcp4: true`.
- `evidence/linux-ping-gw-after-reboot.txt` — confirms that gateway `10.0.2.2` was reachable after reboot.
- `evidence/linux-ping-dns-after-reboot.txt` — confirms that `google.com` resolved and replied after reboot.
- `transcript-linux.md` — complete Linux diagnostic transcript.

**Linux evidence note:** The transcript lists the post-reboot `ping -c 4 8.8.8.8` command without `tee`. Therefore, do not claim that its output was saved in `evidence/linux-ping-gw.txt` unless that file is checked and confirmed. If the VM is still available, rerun the test and save it as `evidence/linux-ping-ip-after-reboot.txt`.

### Windows

- `transcript-windows.md` — Windows diagnostic transcript, including the initial connectivity tests, DNS investigation, configuration change, and post-reboot verification.
- The transcript records that the Windows VM could reach `10.0.2.1` and `8.8.8.8`, but could not resolve `google.com` while using DNS server `10.255.255.53`.
- It also records the successful lookup using `8.8.8.8`, the DNS configuration change, and successful `nslookup` and `ping google.com` tests after reboot.

Add any separately saved raw Windows command outputs to this section and link to their actual filenames.

## 5. What I would do differently

On Ubuntu, I lost time because I forgot the packet count in one `ping -c` command and mistyped the Netplan filename when opening it in Nano. Also, the failed ping message went to `stderr`, so `tee` did not capture it in the evidence file. Next time, I will use tab completion for filenames and `2>&1 | tee` when I need to capture both standard output and error messages.

I would also save every verification command's output immediately, using a distinct and descriptive filename, especially after reboot. This makes the evidence easier to verify and prevents a transcript from referring to the wrong output file.
