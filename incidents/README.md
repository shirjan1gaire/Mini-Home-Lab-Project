[← Back to the home lab](../README.md)

# Incident reports

I tested three ways a website can fail on my Ubuntu server. Each time, I checked what a visitor would see and what I needed to do to bring the site back.

| Report | What happened | How I confirmed recovery |
| :--- | :--- | :--- |
| [**INC-001 · Website outage**](./INC-001-nginx-outage.md) | I stopped Nginx. SSH worked, but the site wouldn’t load. | Windows connected on port 80 and the home page loaded. |
| [**INC-002 · Missing page**](./INC-002-file-recovery.md) | I removed one file. Nginx returned HTTP 404. | The restored file matched the original byte for byte and returned HTTP 200. |
| [**INC-003 · Automatic restart**](./INC-003-nginx-recovery.md) | I forced Nginx to crash. Ubuntu restarted it five seconds later. | The home page returned HTTP 200. I also tested both Discord alerts separately. |

**Where to start**  
Open [the outage report](./INC-001-nginx-outage.md) to see how I narrowed down the problem from Windows. Then compare it with [the crash test](./INC-003-nginx-recovery.md) to see how recovery worked without a manual restart.

*All three were controlled exercises on `LAB-SRV-01`. The IP addresses shown are examples from the [network diagram](../README.md#22-switch-to-bridged-networking).*
