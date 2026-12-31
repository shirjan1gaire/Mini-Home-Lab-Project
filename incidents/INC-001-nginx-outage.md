[Home lab](../README.md) &nbsp; / &nbsp; [Incident reports](./) &nbsp; / &nbsp; **INC-001**

# The website was down, but SSH still worked

**Resolved** &nbsp; · &nbsp; Lab exercise &nbsp; · &nbsp; `LAB-SRV-01` &nbsp; · &nbsp; December 24, 2026

I stopped Nginx on purpose to see how I could diagnose an outage from Windows. I restored the site over SSH without rebooting Ubuntu or changing the firewall.

## 1. Find where the connection failed

I tested the same server three ways. Each check narrowed down the problem.

| Check from Windows | Result | What I learned |
| :--- | :--- | :--- |
| Ping | Replies received | The server was reachable. |
| SSH · Port 22 | Connected | I could still sign in remotely. |
| HTTP · Port 80 | Failed | The browser could not connect to the web server. |

## 2. Check Nginx on Ubuntu

Over SSH, I found Nginx was `inactive (dead)`. I checked the listening ports with `ss` and confirmed that nothing was accepting connections on port 80.

<details>
<summary>Show the Ubuntu checks</summary>

```bash
systemctl status nginx --no-pager
sudo ss -tlnp | grep ':80 '
sudo journalctl -u nginx -n 10 --no-pager
```

</details>

## 3. Bring the site back online

I ran `sudo systemctl start nginx` and checked that `systemctl is-active nginx` returned `active`.

![Ubuntu journal showing Nginx stop at 20:16:50 and start at 20:21:52](https://github.com/user-attachments/assets/23b8c147-fff6-49ac-9f97-d3fe6aa5701d)

*The service log shows the manual stop and the start that followed.*

Back on Windows, I tested port 80 again and refreshed the browser. The connection succeeded and my home page loaded.

```powershell
Test-NetConnection 192.168.1.220 -Port 80
```

![PowerShell showing TcpTestSucceeded set to True](https://github.com/user-attachments/assets/4d1c3e76-c3f4-4dfb-aace-653d6ec50973)

*Example addresses from the network diagram — Windows `192.168.1.20` → Ubuntu `192.168.1.220`.*

> **What I learned**  
> Ping told me the server was reachable. Opening the home page confirmed that the website was working again.

---

**Website outage** &nbsp; · &nbsp; [File recovery](./INC-002-file-recovery.md) &nbsp; · &nbsp; [Automatic restart](./INC-003-nginx-recovery.md)
