![Hunter Fennell - Systems Administration](images/banner.svg)

# Infrastructure Portfolio

Tier 1 service desk at Yardstick Technologies (MSP), Edmonton AB. NAIT DMIT System Administration grad (2026). Running a Proxmox homelab on the side. Working on Network+.

**Site:** https://xenosdreams-it.github.io/General-Portfolio/
**LinkedIn:** https://www.linkedin.com/in/hunter-fennell-64242026a

## Profile

| | |
|---|---|
| Role | Service Desk Analyst (Tier 1), Yardstick Technologies |
| Education | Diploma, System Administration, NAIT, 2026 (3.67 GPA, Dean's Honour Roll x4) |
| Certs | CompTIA A+, Cisco IT Essentials |
| In progress | CompTIA Network+ |
| Focus | Infrastructure and networking |

## Experience

**Service Desk Analyst, Tier 1** · Yardstick Technologies (MSP) · Jun 2026 – present

- First-line support for SMB clients by phone, email and remote session. Ticket queue, Tier 2 escalation.
- Client knowledge bases for issue resolution per client standards.
- Site champion / main contact liaison: approvals, outage and account-compromise notifications, larger incidents.
- Per-client scope agreements. Out-of-scope work approved through the client contact first.
- M365 / Entra ID: accounts, licensing, MFA resets, shared mailboxes, delegation, Outlook repair.
- AD: users, groups, OU organization, GPO application.
- Security: compromised-account lockdown and triage, spam blocking.
- FortiClient VPN, mapped drives, IP printers and drivers, BitLocker recovery, hardware triage and warranty.
- LOB apps (Adobe, QuickBooks, Sage, Zoom), RDP server access, ConnectWise Automate.

## Projects

| Project | Environment | Stack | Write-up |
|---|---|---|---|
| Multi-Site AD Enterprise (capstone, solo) | VMware, 3 sites / 3 subnets | Server 2019, AD DS, pfSense, AD CS, DFS-N/DFS-R, GPO, PowerShell, Docker, Rocket.Chat | [capstone](https://xenosdreams-it.github.io/General-Portfolio/projects/capstone.html) |
| Secure Chat Line | Proxmox VE | Debian 12 LXC, Ubuntu VM, Tailscale, Docker Compose, Rocket.Chat, MongoDB 6 | [secure-chat](https://xenosdreams-it.github.io/General-Portfolio/projects/secure-chat.html) |
| Proxmox Homelab | Bare-metal Proxmox VE | Debian 12 LXC, Tailscale subnet router, ZFS mirror, Jellyfin | [proxmox-homelab](https://xenosdreams-it.github.io/General-Portfolio/projects/proxmox-homelab.html) |
| Secure Boot Workstation | Desktop | CachyOS, Windows 11, Limine, sbctl, Btrfs | [secure-dual-boot-workstation](https://xenosdreams-it.github.io/General-Portfolio/projects/secure-dual-boot-workstation.html) |
| Exchange DAG Recovery | NAIT coursework | Exchange, Failover Clustering, AD, PowerShell | [exchange-dag](https://xenosdreams-it.github.io/General-Portfolio/projects/exchange-dag.html) |
| Network Security Labs | NAIT coursework | Wireshark, pfSense, Kali, Nmap, OpenVAS | |
| Server Admin Labs | NAIT coursework | AD, DNS, DHCP, Exchange DAG, SharePoint 2019 farm, RDS, WAC with two-tier PKI, LAMP, Webmin | |
| Digital Forensics Labs | NAIT coursework | Volatility, Autopsy, PhotoRec, VeraCrypt, Metasploit, hash cracking | |

### Multi-Site AD Enterprise

- Forest root `techlabs.com` (Edmonton), second tree `designlabs.com` (Calgary), child domain `learning.designlabs.com` (Red Deer). Each domain in its own AD site and subnet.
- Cross-tree name resolution via conditional forwarders, verified with `nslookup -type=SRV`, `nltest /dsgetdc` and `w32tm` before promotion.
- 320 users bulk-created from CSV with PowerShell, full attributes including manager and department.
- PSO for Server Support, AppLocker (Notepad++ deny rule), roaming profiles with disk quotas, Enterprise Root CA with GPO auto-enrollment.
- Cross-domain DFS with two universal groups per domain (Read / Modify), NTFS doing the restriction.
- Rocket.Chat behind Nginx on 443 with an Enterprise CA cert. Browsers rejected it until it was reissued with a SAN.
- Cross-domain logins broken by a `255.0.0.0` mask on the client; fixed and verified with `Test-NetConnection` on 88/389/445.
- DNS replication failures traced to a leftover pfSense rule blocking one of the VMnets. Helped other students fix the same issue.

### Secure Chat Line

- Debian 12 LXC (`tailct`) as a Tailscale subnet router advertising the LAN. No inbound ports open on the edge.
- Rocket.Chat + MongoDB 6 (replica set) in Docker Compose.
- Docker in an unprivileged LXC failed on `net.ipv4.ip_unprivileged_port_start`. A privileged LXC failed on AppArmor. Moved the stack to an Ubuntu VM.
- Known gap: WireGuard ends at the subnet router, so the hop to the VM is plain HTTP on the LAN. Fix: TLS in front of Rocket.Chat and firewall 3000 to `tailct` only, or put Tailscale on the VM directly.

## Homelab

| Service | Platform | Notes |
|---|---|---|
| Proxmox VE | Bare metal | LXC containers and VMs |
| Tailscale subnet router | Debian 12 LXC | Remote access to the LAN, no port forwarding. Tested as an exit node, then reverted |
| Vaultwarden | LXC | Published through a separate Tailscale LXC with `tailscale serve` |
| Jellyfin | Debian LXC | Dedicated ZFS dataset on mirrored 15K RPM drives |
| Game servers | Debian | Steam-based dedicated servers |
| Local AI inference | Raspberry Pi 5 + AI HAT | LM Studio, testing on-prem inference vs. cloud |
| Workstation | CachyOS + Windows 11 | Limine, Secure Boot with custom keys via `sbctl`, Btrfs root |

## Scripts

PowerShell and Bash admin menu scripts from coursework: [scripts/](scripts/README.md)

## Skills

- **Windows / Identity:** AD DS, AD CS, Group Policy, DFS, Microsoft 365, Entra ID, Exchange Online
- **Networking:** DNS, DHCP, pfSense, Tailscale / WireGuard, FortiClient VPN
- **Linux / Virtualization:** Proxmox VE, LXC, Docker, Debian, Ubuntu, Arch (CachyOS)
- **Scripting:** PowerShell, Bash
- **Tooling:** ConnectWise Automate, Wireshark, Nmap, VMWare
