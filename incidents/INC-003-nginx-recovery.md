[Home lab](../README.md) &nbsp; / &nbsp; [Incident reports](./) &nbsp; / &nbsp; **INC-003**

# Recovering automatically after an Nginx crash

**Resolved** &nbsp; · &nbsp; Lab exercise &nbsp; · &nbsp; `LAB-SRV-01` &nbsp; · &nbsp; December 25, 2026

I forced Nginx to crash and checked whether Ubuntu could bring the website back without my help. The system log showed **one automatic restart five seconds after the crash**.

## 1. Test the restart policy

In the [first drill](./INC-001-nginx-outage.md), I stopped Nginx deliberately and started it by hand. This time I used `SIGKILL` to simulate an unexpected failure.

I had configured `systemd`, Ubuntu’s service manager, to restart Nginx on failure. The setting matters because an intentional service stop should leave Nginx offline until I start it again.

## 2. Check the website before reporting recovery

In a separate alert test, I watched the messages from my [Python monitor](../scripts/nginx_alerts.py) in Discord.

| Alert | What triggered it |
| :--- | :--- |
| **Nginx unavailable** | The monitor found the service inactive. |
| **Nginx recovered** | Nginx was active again and the home page returned **HTTP 200**. |

![Discord server alerts showing Nginx unavailable followed by Nginx recovered and HTTP 200](https://github.com/user-attachments/assets/da9d27ff-6f30-4878-83b4-c6edf4e16e7f)

*The two messages show the outage and recovery. The five-second interval came from the Ubuntu log and measures the restart only.*

> **What I learned**  
> A running process is only part of the check. I wanted the recovery alert to tell me that someone could actually load the home page.

---

[Website outage](./INC-001-nginx-outage.md) &nbsp; · &nbsp; [File recovery](./INC-002-file-recovery.md) &nbsp; · &nbsp; **Automatic restart**
