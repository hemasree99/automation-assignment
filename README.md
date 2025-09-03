# Automated Infrastructure Monitoring and Management

A ready-to-run scaffold for the Week 4 Scripting & Automation assignment.

## Project layout
```
automation-assignment/
├─ monitor.ps1                 # Windows: CPU/memory monitoring with email alerts
├─ weather.py                  # Python: weather API logging (OpenWeatherMap)
├─ maintenance.sh              # Linux: cleanup + /var/www backup with logging
├─ ansible/
│  ├─ inventory.ini            # Add your host(s) under [webservers]
│  ├─ nginx_playbook.yml       # Idempotent Nginx setup
│  └─ files/nginx.conf         # Minimal Nginx config
├─ logs/                       # Local logs (weather.py writes here)
└─ .gitignore
```

## Prereqs
- **Windows (PowerShell):** PowerShell 5.1+ and permission to run unsigned scripts (`Set-ExecutionPolicy RemoteSigned` in an elevated shell).
- **Linux (bash):** sudo privileges to write `/var/log` and `/backup`.
- **Python:** 3.9+ and `pip install requests`.
- **Ansible:** control node with Ansible installed; target is Debian/Ubuntu (uses `apt`).

## Task 1 — PowerShell monitor
1. Open PowerShell as Administrator.
2. Optional thresholds and mail settings via environment vars:
   ```powershell
   setx CPU_THRESHOLD 80
   setx MEM_THRESHOLD 75
   setx SMTP_SERVER "smtp.example.com"
   setx ALERT_TO "you@example.com"
   setx ALERT_FROM "monitor@example.com"
   ```
3. Run:
   ```powershell
   .\monitor.ps1
   ```
4. **Schedule (optional):**
   ```powershell
   schtasks /Create /SC MINUTE /MO 5 /TN "ServerMonitor" /TR "powershell -ExecutionPolicy Bypass -File `"%CD%\monitor.ps1`""
   ```

## Task 2 — Python weather collector
1. Create and activate a venv (optional):
   ```bash
   python3 -m venv .venv && source .venv/bin/activate
   pip install requests
   ```
2. Set env vars and run:
   ```bash
   export OPENWEATHER_API_KEY="YOUR_KEY"
   export CITY="London"
   python weather.py
   ```
3. Logs: `./logs/weather.log`

## Task 3 — Linux maintenance
1. Make executable and run with sudo:
   ```bash
   chmod +x maintenance.sh
   sudo ./maintenance.sh
   ```
2. **Cron (optional):**
   ```bash
   sudo crontab -e
   # Run daily at 02:30
   30 2 * * * /path/to/maintenance.sh
   ```

## Task 4 — Ansible Nginx
1. Edit `ansible/inventory.ini` with your host(s).
2. Test connectivity:
   ```bash
   cd ansible
   ansible -i inventory.ini webservers -m ping
   ```
3. Apply:
   ```bash
   ansible-playbook -i inventory.ini nginx_playbook.yml
   ```

## Task 5 — Git
```bash
git init
echo "*.log" >> .gitignore
git add .
git commit -m "Initial commit of automation scripts"
# Create repo on GitHub, then:
git branch -M main
git remote add origin <YOUR_GITHUB_REPO_URL>
git push -u origin main

# Feature branch example
git checkout -b feature/new-metric
# (make a change, e.g., add disk usage check)
git commit -am "Add disk usage metric to monitor.ps1"
git push -u origin feature/new-metric
```
