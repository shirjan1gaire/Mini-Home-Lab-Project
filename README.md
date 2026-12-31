<picture><img src="portfolio-images/banner.png" width="100%" alt="Mini Data Center Infrastructure Home Lab · Shirjan Gaire"></picture>
>
**Project Goal:** While preparing for the CompTIA Network+ exam during winter break, I wanted to put the networking concepts I was learning into practice. Using two laptops and a virtual Ubuntu server, I built a mini data center home lab to gain hands-on experience configuring network services, securing infrastructure, and troubleshooting real world IT scenarios.


<picture><img src="https://github.com/user-attachments/assets/05285d50-755c-42ff-865f-c78eafe84f95" width="780" alt="Windows laptop with btop beside a MacBook running UTM"></picture>

*My lab setup. The Windows laptop on the left displays server activity in btop. The MacBook on the right hosts the Ubuntu virtual machine in UTM.*

<picture><img src="https://github.com/user-attachments/assets/94d924e0-4ae0-4e95-bb30-567ff26863e7" width="76%" alt="Project Overview showing all ten home lab chapters"></picture>

## Tools & Technologies

<table>
  <thead>
    <tr>
      <th>Area</th>
      <th>Tools &amp; technologies</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Virtualization</strong></td>
      <td><code>macOS</code> <code>UTM</code> <code>Ubuntu Server</code></td>
    </tr>
    <tr>
      <td><strong>Networking &amp; security</strong></td>
      <td><code>Netplan</code> <code>OpenSSH</code> <code>UFW</code></td>
    </tr>
    <tr>
      <td><strong>Web &amp; file services</strong></td>
      <td><code>Nginx</code> <code>HTML</code> <code>CSS</code> <code>Samba</code></td>
    </tr>
    <tr>
      <td><strong>Monitoring</strong></td>
      <td><code>Python</code> <code>psutil</code> <code>cron</code> <code>btop</code> <code>Glances</code></td>
    </tr>
    <tr>
      <td><strong>Data analysis</strong></td>
      <td><code>R</code> <code>tidyverse</code> <code>ggplot2</code> <code>patchwork</code></td>
    </tr>
    <tr>
      <td><strong>Backup &amp; recovery</strong></td>
      <td><code>Bash</code> <code>tar</code> <code>SCP</code> <code>PowerShell</code> <code>Windows Task Scheduler</code></td>
    </tr>
    <tr>
      <td><strong>Incident response</strong></td>
      <td><code>systemd</code> <code>journalctl</code> <code>curl</code> <code>Discord webhooks</code></td>
    </tr>
    <tr>
      <td><strong>Documentation</strong></td>
      <td><code>VS Code</code> <code>Git</code> <code>GitHub</code> <code>Markdown</code> <code>draw.io</code></td>
    </tr>
  </tbody>
</table>

## 01: Building the Infrastructure

**Goal:** Run Ubuntu Server alongside macOS on my MacBook.

### <ins>1.1: Create the virtual machine</ins>

I created LAB-SRV-01 in UTM and chose Ubuntu Server for ARM64 to match my MacBook’s processor.

<picture><img src="https://github.com/user-attachments/assets/df950b2d-2ab6-4361-8a94-92c82ac290d6" width="76%" alt="UTM on a MacBook Air hosts Ubuntu Server with 2 vCPUs, 4 GiB RAM and a 30 GiB virtual disk"></picture>

***For privacy, I replaced IP addresses and MAC addresses with examples throughout the portfolio.***

### <ins>1.2: Install Ubuntu Server</ins>

I booted the Ubuntu installer and used guided setup to prepare the virtual disk.

## 02: Connecting the Network

**Goal:** Manage Ubuntu from my Windows laptop using SSH.

### <ins>2.1: Test the default network</ins>

Ubuntu could reach the internet, but Windows couldn’t reach Ubuntu. UTM’s default NAT mode placed the VM on a separate network.

### <ins>2.2: Switch to bridged networking</ins>

I bridged the VM to my home network, resolved an IP conflict with an unused static address in Netplan, and connected from Windows over SSH.

<details>
<summary><strong>Before · NAT &nbsp; / &nbsp; After · Bridged</strong><br><picture><img src="https://github.com/user-attachments/assets/3515421c-8d1a-4366-9852-4ce442e7cc2e" width="48%" alt="Ubuntu behind a virtual gateway on a separate subnet"></picture> <picture><img src="https://github.com/user-attachments/assets/adebcd1b-cc61-4d20-b90d-668174c23e10" width="48%" alt="Windows connects to Ubuntu over SSH on the same LAN"></picture><br><em>Click to expand or collapse both images</em></summary>

**Before · NAT**

<picture><img src="https://github.com/user-attachments/assets/3515421c-8d1a-4366-9852-4ce442e7cc2e" width="100%" alt="Ubuntu behind a virtual gateway on a separate subnet (expanded)"></picture>

**After · Bridged**

<picture><img src="https://github.com/user-attachments/assets/adebcd1b-cc61-4d20-b90d-668174c23e10" width="100%" alt="Windows connects to Ubuntu over SSH on the same LAN (expanded)"></picture>

</details>

## 03: Securing the Server

**Goal:** Control who could connect to the server and sign in.

### <ins>3.1: Secure SSH access</ins>

I generated an Ed25519 key pair on Windows and added the public key to Ubuntu. After testing it, I disabled password and root logins over SSH.

### <ins>3.2: Restrict incoming traffic</ins>

I set UFW to block incoming traffic by default and allowed local connections to SSH (22), HTTP (80), and Samba (445).

<picture><img src="https://github.com/user-attachments/assets/a8daedfa-802a-4927-8e87-ac80226fc787" width="76%" alt="UFW allows SSH from the local network, then Ubuntu verifies the client’s key"></picture>

## 04: Deploying Services

**Goal:** Host a website and share files over my local network.

### <ins>4.1: Host a website with Nginx</ins>

I hosted my HTML and CSS site with Nginx on Ubuntu. After opening it from Windows, I verified HTTP 200 in the access log.

### <ins>4.2: Share files with Samba</ins>

I restricted the HomeLab Samba share to one user, saved a file from Windows, and read it on Ubuntu.

<picture><img src="https://github.com/user-attachments/assets/40ac32a4-9dfc-4221-8264-781c62b36adc" width="76%" alt="Nginx website redesign preview and Samba file sharing test from Windows to Ubuntu"></picture>

## 05: Monitoring Infrastructure

**Goal:** Track server performance and check that services were running.

### <ins>5.1: Monitor the server in real time</ins>

I used btop to identify CPU and memory usage by process. An SSH tunnel let me view Glances without opening another firewall port.

### <ins>5.2: Automate health checks and visualize trends</ins>

Cron ran my Python health check every five minutes. I plotted the results with ggplot2 in R. All 24 checks found Nginx, SSH, Samba, and Glances active.

<details>
<summary><strong>Live monitoring · btop &nbsp; / &nbsp; Recorded performance · R</strong><br><picture><img src="https://github.com/user-attachments/assets/3d1ec2e4-4cc2-4008-be0f-bfde945cf0bd" width="48%" alt="Live CPU, memory, network and process activity in btop"></picture> <picture><img src="https://github.com/user-attachments/assets/d3a10a0a-5ef5-4134-a801-6786ef0ccf0b" width="48%" alt="R dashboard showing resource usage and service status across 24 checks"></picture><br><em>Click to expand or collapse both images</em></summary>

**Live monitoring · btop**

<picture><img src="https://github.com/user-attachments/assets/3d1ec2e4-4cc2-4008-be0f-bfde945cf0bd" width="100%" alt="Live CPU, memory, network and process activity in btop (expanded)"></picture>

**Recorded performance · R**

<picture><img src="https://github.com/user-attachments/assets/d3a10a0a-5ef5-4134-a801-6786ef0ccf0b" width="100%" alt="R dashboard showing resource usage and service status across 24 checks (expanded)"></picture>

</details>

*CPU usage peaked at 11%. Short outages could occur between checks.*

## 06: Simulating a Data Center Environment

**Goal:** Test when temperature and humidity readings would trigger alerts.

### <ins>6.1: Simulate 24 hours of sensor data</ins>

I simulated five-minute readings in Python, modeling a midday cooling failure and an evening humidity spike.

### <ins>6.2: Analyze the alerts</ins>

My R plots showed temperature reaching 33.1°C, above the 30°C critical limit. Humidity peaked at 68.8%, triggering a warning below the 70% critical limit.

<details>
<summary><picture><img src="https://github.com/user-attachments/assets/30613521-4a23-4016-96b2-be4e65f237ff" width="560" alt="Simulated temperature, humidity, and alert levels over 24 hours"></picture><br><em>Click to expand or collapse</em></summary>

<picture><img src="https://github.com/user-attachments/assets/30613521-4a23-4016-96b2-be4e65f237ff" width="100%" alt="Simulated temperature, humidity, and alert levels over 24 hours (expanded)"></picture>

</details>

*Of 288 simulated readings, 247 were normal, 27 triggered warnings, and 14 were critical.*

## 07: Backup and Disaster Recovery

**Goal:** Keep a second copy of the website and test file recovery.

### <ins>7.1: Automate website backups</ins>

I scheduled nightly Bash backups with cron and kept seven days on Ubuntu. I scheduled PowerShell transfers to Windows and verified two existing copies with SHA-256.

### <ins>7.2: Restore a missing page</ins>

I removed a test page (HTTP 404) and restored it from backup. The file matched the original byte for byte and returned HTTP 200.

<picture><img src="https://github.com/user-attachments/assets/dd73b332-371c-40b6-91d7-4f95dbb58182" width="76%" alt="Ubuntu archives support both Windows backups and local file recovery"></picture>

## 08: Troubleshooting and Incident Response

**Goal:** Diagnose a website outage and test automatic recovery.

### <ins>8.1: Trace the outage</ins>

I stopped Nginx to simulate an outage. SSH still worked, but Nginx was inactive and nothing was listening on port 80.

### <ins>8.2: Test automatic recovery</ins>

I configured systemd to restart Nginx on failure, then forced a crash. The logs showed one restart five seconds later. The homepage returned HTTP 200.

<picture><img src="https://github.com/user-attachments/assets/5da2c2b4-9c1b-4a34-9f77-ab3b45885fd6" width="76%" alt="Nginx crash, automatic restart and HTTP verification"></picture>

## 09: Discord Alerts

**Goal:** Get notified when Nginx goes offline and when the website responds again.

### <ins>9.1: Connect the monitor to Discord</ins>

A brief outage could fall between five-minute checks, so I built a separate Python monitor for Nginx.

I connected it to #server-alerts through a Discord webhook and verified delivery with a “Monitoring System Online” message.

To avoid duplicate alerts, I set the monitor to report only outages and recoveries.

### <ins>9.2: Test outage and recovery alerts</ins>

In a separate test, I stopped Nginx. Discord displayed a red “Nginx unavailable” alert naming the server.

Once Nginx restarted, the monitor checked the homepage. It sent the green “Nginx recovered” alert only after receiving HTTP 200.

<picture><img src="https://github.com/user-attachments/assets/2d75356b-889b-42ad-8774-cfc2cbc294e8" width="765" alt="Discord outage and recovery alerts with an illustrated channel sidebar"></picture>>

## 10: Final System Checks

**Goal:** Confirm the lab was ready after recovery.

### <ins>10.1: Check the services</ins>

Nginx, SSH, Samba, Glances, the alert monitor, and cron were running. I found no failed systemd units.

### <ins>10.2: Review access and automation</ins>

I verified that UFW restricted SSH, HTTP, and Samba to my local network. Cron still scheduled five-minute health checks and nightly backups.

<picture><img src="https://github.com/user-attachments/assets/bb6c770d-db89-4670-b9df-de014754a8eb" width="76%" alt="Six active services, zero failed units and three ports open to the local network"></picture>

## Script Reference

| Script | Purpose |
| --- | --- |
| [health_check.py](scripts/health_check.py) | Logs CPU, memory, disk, and service status. |
| [server-performance-analysis.R](scripts/server-performance-analysis.R) | Visualizes the server health-check data. |
| [environmental_monitor.py](scripts/environmental_monitor.py) | Simulates temperature and humidity readings and classifies alerts. |
| [environmental-analysis.R](scripts/environmental-analysis.R) | Plots the simulated environmental readings and alert levels. |
| [backup.sh](scripts/backup.sh) | Creates and verifies website backup archives. |
| [Pull-WebsiteBackup.ps1](scripts/Pull-WebsiteBackup.ps1) | Pulls website backups to the Windows laptop. |
| [nginx_alerts.py](scripts/nginx_alerts.py) | Sends Discord alerts for Nginx outages and recovery. |


## Incident Reference

| Incident | Purpose |
| --- | --- |
| [INC-001 · Nginx outage](incidents/INC-001-nginx-outage.md) | Diagnose why the website was down while SSH still worked, then restore access from Windows. |
| [INC-002 · File recovery](incidents/INC-002-file-recovery.md) | Restore a missing web page from backup and verify that it matched the original byte for byte. |
| [INC-003 · Automatic recovery](incidents/INC-003-nginx-recovery.md) | Test whether Nginx restarted after a crash and verify Discord alerts for both failure and recovery. |
