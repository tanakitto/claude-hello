# Claude Hello ⏰

**Start your Claude 5-hour usage window before you sit down.**

Claude's Pro/Max usage limit runs in 5-hour windows that start with your first message.
If you start working at 9:00, your limit resets at 14:00, even if you hit it at 10:30.

Claude Hello sends a tiny `Hello` (using Haiku, the cheapest model) on a schedule, so a
window is always already running. Send one at 06:07 and the window resets at 11:07,
two hours into your morning instead of five.

> Not affiliated with Anthropic. Uses your own Claude account through the official
> Claude Code CLI. Each ping uses a very small amount of your limit.

### Who this is for

Under the hood, Claude Hello is just a Claude Code **scheduled task** that says "Hello".
If you already know scheduled tasks, you don't need this: set one up yourself with
[these settings](#b-claude-code-scheduled-task-runs-on-anthropics-cloud).

It's made for people who are new to Claude, don't know scheduled tasks exist, or find
setting one up confusing (which times? which model? why not every 5 hours?). Drop in
the skill file and Claude works out your times and sets it up for you.

---

## Easiest: let Claude set it up (2 minutes, no coding)

1. Download [`skills/claude-hello/SKILL.md`](skills/claude-hello/SKILL.md). It's one page of
   plain instructions for Claude. Read it first: it's good practice with any file you hand to Claude.
2. Open the **Claude desktop app → Code tab** (or Claude Code in a terminal) and start a new session.
3. Drag the file in and type: **Set this up for me.**
4. Claude asks when you usually start, works out your 4 ping times, creates a cloud
   scheduled task (Haiku, no connectors), and runs it once to test it.

It runs in Anthropic's cloud, so it works with your computer off. To change or pause it
later, drag the file in again and say "move my Claude Hello pings later" or "pause Claude Hello".

**Want it installed for good?** Put the folder at `~/.claude/skills/claude-hello/`
(Windows: `%USERPROFILE%\.claude\skills\claude-hello\`). Then just say "set up Claude Hello" any time.

---

## Other ways to run it

| Option | Works with PC off? | Setup |
|---|---|---|
| **A. GitHub Actions** | ✅ yes | 5 minutes, free GitHub account |
| **B. Claude Code scheduled task, by hand** | ✅ yes | 2 minutes, nothing to install |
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

Open **claude.ai/code/routines → New task → Set up manually**:

- Name: `Claude Hello`. Instructions: `Reply with just: Hello. Do not use any tools.`
- Model: **Haiku**.
- Trigger: **Schedule → Custom**. The box starts with your time zone (e.g. `CRON_TZ=Asia/Bangkok`).
  After it, put your 4 times, e.g. `20 6,11,16,21 * * *`, and check the English preview.
- Repository: **None**. Under "Runs with", remove every connector.
- **Create**, then **Run now** to test.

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
20 0,5,10,15 * * * /full/path/to/mac-linux/hello.sh
```

---

## Choosing your times

Use **4 pings, 5 hours apart**, and leave the remaining 9 hours empty overnight.
Pick the time of your **first ping**: about 2 to 3 hours before you usually start.

Why not 5 pings? A window lasts 5 hours. A 5th ping late at night starts a window
that's still running when the morning ping fires, so the morning ping does nothing
and your day's chain starts late.

Example for someone who starts at 09:00:

| Local time pings | Your first reset |
|---|---|
| 06:20, 11:20, 16:20, 21:20 | 11:20 |

GitHub Actions uses **UTC**. Subtract your UTC offset. For Bangkok (UTC+7), local
06:20 is 23:20 UTC the day before, so the line becomes:

```yaml
- cron: "20 23,4,9,14 * * *"
```

**Tip:** if you use Claude late at night, that window can still be running at your
first ping and swallow it. Set the first ping a bit later, or check the reset time
in Claude's usage panel and set the first ping just after it.

## Good to know

- GitHub can start scheduled runs 5 to 30 minutes late when it's busy. Start times
  just after the hour (`:07`) help.
- GitHub pauses scheduled workflows in repos with no activity for 60 days. If that
  happens, you'll get an email. Click **Enable workflow** to restart it.
- The token from `claude setup-token` expires after a year. Make a new one and update the secret.
- If you've already hit your limit, the ping fails until the window resets. That's harmless.

## License

MIT
