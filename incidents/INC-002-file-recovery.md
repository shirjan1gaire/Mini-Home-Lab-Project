[Home lab](../README.md) &nbsp; / &nbsp; [Incident reports](./) &nbsp; / &nbsp; **INC-002**

# Restoring a missing web page

**Resolved** &nbsp; · &nbsp; Lab exercise &nbsp; · &nbsp; `LAB-SRV-01`

I moved `testing.html` out of the website folder to simulate an accidental deletion. I restored just that page from backup and verified that it matched the original byte for byte.

## 1. Identify what was missing

When I opened the page from Windows, Nginx sent back an error page. That response told me the web server was still running, so I checked the file before touching the service.

![Nginx returning 404 Not Found for the missing page](https://github.com/user-attachments/assets/e8b17ed8-9fc2-49f8-b814-2cf08aa3f5d3)

*Before recovery, Nginx answered the request but could not find the page.*

## 2. Restore one file

I checked the latest archive from my [backup script](../scripts/backup.sh) and found `html/testing.html`. I extracted that file into `/var/www/html/`, leaving the rest of the site alone.

## 3. Verify the restored page

I kept the original in `/tmp` so I could compare it with the restored copy.

| Check | Result |
| :--- | :--- |
| SHA-256 checksums | Both files had the same checksum. |
| Byte comparison with `cmp` | Every byte matched. |
| Local request with `curl` | Nginx returned **HTTP 200 OK**. |
| Windows browser | The restored page loaded correctly. |

![Ubuntu terminal showing matching SHA-256 checksums, a successful file comparison and HTTP 200](https://github.com/user-attachments/assets/4bbaaeee-1b50-41a9-b912-165de7bb907d)

*The last two results confirm that the file matched and Nginx could serve it.*

> **What I learned**  
> A successful page load tells me the site is responding. Comparing the files tells me I recovered the right content. This drill used a local archive, so it only tested recovery while the VM was available.

---

[Website outage](./INC-001-nginx-outage.md) &nbsp; · &nbsp; **File recovery** &nbsp; · &nbsp; [Automatic restart](./INC-003-nginx-recovery.md)
