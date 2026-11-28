# Claude Hello ⏰

**Start your Claude 5-hour usage window before you sit down.**

Claude's Pro/Max usage limit runs in 5-hour windows that start with your first message.
If you start working at 9:00, your limit resets at 14:00, even if you hit it at 10:30.

Claude Hello sends a tiny `Hello` (using Haiku, the cheapest model) on a schedule, so a
window is always already running. Send one at 06:07 and the window resets at 11:07,
two hours into your morning instead of five.

> Not affiliated with Anthropic. Uses your own Claude account through the official
> Claude Code CLI. Each ping uses a very small amount of your limit.

---

## Pick a way to run it

| Option | Works with PC off? | Setup |
|---|---|---|
| **A. GitHub Actions** (recommended) | ✅ yes | 5 minutes, free GitHub account |
| **B. Claude Code scheduled task** | ✅ yes | 2 minutes, nothing to install |
| **C. Windows Task Scheduler** | ❌ PC must be on or asleep | 1 command |
| **D. macOS / Linux cron** | ❌ computer must be on | 1 line |

All options need a paid Claude plan (Pro, Max, Ultra, Team or Enterprise).

---

### A. GitHub Actions (runs on GitHub's servers)

1. Install Claude Code on your computer ([guide](https://code.claude.com/docs)), then run:
   ```
   claude setup-token
   ```
   Log in, then copy the token it prints. It lasts one year.
2. Click **Use this template → Create a new repository**. Make it **Private**.
3. In your new repo go to **Settings → Secrets and variables → Actions → New repository secret**.
   - Name: `CLAUDE_CODE_OAUTH_TOKEN`
   - Value: the token from step 1
4. Go to **Actions → Claude Hello → Run workflow** to test it. A green tick means it worked.
5. Set your times in `.github/workflows/hello.yml` (see [Choosing your times](#choosing-your-times)).

**Keep the token secret.** It gives access to your Claude subscription. Never paste it
into a file, an issue or a public repo. Only put it in the repo secret.

### B. Claude Code scheduled task (runs on Anthropic's cloud)

In Claude Code, run `/schedule` (or open **Scheduled tasks** at claude.ai/code) and create a task:

- Prompt: `Reply with just: Hello`
- Schedule: Custom, `7 0,5,10,15,20 * * *` (add `CRON_TZ=Asia/Bangkok ` in front to use your own time zone)

Tasks can run at most once an hour, which is plenty here.

### C. Windows

Download the `windows` folder, open PowerShell in it and run:

```powershell
.\install.ps1 -StartAt 06:07
```

It copies the script to `%USERPROFILE%\.claude-hello`, then pings every 5 hours 1 minute from
that time. It wakes the PC from sleep and catches up if a run was missed.
Log: `%USERPROFILE%\.claude-hello\hello.log`. Remove it with `.\install.ps1 -Uninstall`.

### D. macOS / Linux

```bash
chmod +x mac-linux/hello.sh
crontab -e
# add this line (local time):
7 0,5,10,15,20 * * * /full/path/to/mac-linux/hello.sh
```

---

## Choosing your times

A day has 24 hours, so five pings 5 hours apart leave one 4-hour gap. Put that gap
while you sleep. Pick the hour of your **first ping**: about 2 to 3 hours before you
usually start.

Example for someone who starts at 09:00:

| Local time pings | Your first reset |
|---|---|
| 06:07, 11:07, 16:07, 21:07, 02:07 | 11:07 |

GitHub Actions uses **UTC**. Subtract your UTC offset. For Bangkok (UTC+7), local
06:07 is 23:07 UTC, so the line becomes:

```yaml
- cron: "7 23,4,9,14,19 * * *"
```

## Good to know

- GitHub can start scheduled runs 5 to 30 minutes late when it's busy. Start times
  just after the hour (`:07`) help.
- GitHub pauses scheduled workflows in repos with no activity for 60 days. If that
  happens, you'll get an email. Click **Enable workflow** to restart it.
- The token from `claude setup-token` expires after a year. Make a new one and update the secret.
- If you've already hit your limit, the ping fails until the window resets. That's harmless.

## License

MIT
