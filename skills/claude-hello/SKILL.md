---
name: claude-hello
description: Set up, change, pause or remove "Claude Hello", a cloud scheduled task that sends Claude a tiny "Hello" 4 times a day so the user's 5-hour usage window is already running when they start work. Use when the user says "set up Claude Hello", asks to pre-start or warm up their 5-hour limit, wants their usage limit to reset sooner, or wants to change or stop their Claude Hello pings.
---

# Claude Hello

Claude's Pro/Max usage limit runs in 5-hour windows that start with the first message.
Claude Hello is a scheduled task in Anthropic's cloud that says "Hello" on a schedule
(using Haiku, the cheapest model), so a window is already running when the user sits
down. It works with their computer off. Nothing is installed and no token is needed.

The person you're helping may not be technical. Use plain words, don't show cron syntax
unless they ask, and never ask them to edit files.

## Set it up

### 1. Ask one question

Ask: **"What time do you usually start using Claude?"**

Find their time zone yourself (for example `date +%Z%z` and the system's IANA zone such
as `Asia/Bangkok`; on Windows, `Get-TimeZone`). Confirm it in the same message:
"I'll use Bangkok time (UTC+7). Is that right?" If you can't find it, ask for their city.

### 2. Work out the 4 ping times

Rule: **4 pings, 5 hours apart, then a 9-hour gap overnight.** Don't add a 5th ping: it
starts a window that's still running when the morning ping fires, so the morning ping
does nothing.

- First ping = start time minus 2h40m, rounded to minute :20. Example: start 09:00, first
  ping 06:20, so pings are **06:20, 11:20, 16:20, 21:20** and the first reset is 11:20.
- If the first ping would land between 00:00 and 04:59, say so and suggest it anyway:
  the user's late-night use can otherwise swallow it.
- Use minute 20 (not :00), which avoids the busiest scheduling minute.

Show the plan in one short table: ping times and "your limit first resets at 11:20".
Ask "Should I set this up?" and wait for a yes.

### 3. Check for an existing one

List the user's scheduled tasks (routines). If one is named "Claude Hello", update it
instead of making a second one.

### 4. Create the scheduled task

In Claude Code, use the built-in `/schedule` skill (or the RemoteTrigger tool) to create a
**cloud** scheduled task, not a local one, with exactly these settings:

| Setting | Value |
|---|---|
| Name | `Claude Hello` |
| Prompt | `Reply with just: Hello. Do not use any tools.` |
| Model | the Haiku model (cheapest) |
| Schedule | `CRON_TZ=<IANA zone> 20 <h1>,<h2>,<h3>,<h4> * * *` |
| Repository | none |
| Connectors | **none**: explicitly clear them (with RemoteTrigger, send `clear_mcp_connections: true`) |
| Notifications | off, if the option exists, so the user isn't pinged 4 times a day |

Example schedule for Bangkok, start 09:00: `CRON_TZ=Asia/Bangkok 20 6,11,16,21 * * *`.

If you can't create scheduled tasks from here (for example in the claude.ai chat app),
use the manual steps below instead.

### 5. Test it

Run the task once now. Check that the run finished and replied "Hello". Then tell the
user, in plain words:

- It's set up and runs at those 4 times every day, even with the computer off.
- Each ping uses a very small amount of their limit.
- This test run started a window just now, so today's resets are off by a few hours;
  from tomorrow morning the schedule takes over.
- To check it worked: claude.ai → Settings → Usage shows "Resets at" about 5 hours after
  the last ping.
- Where to see or pause it: claude.ai/code/routines.

## Manual steps (if you can't create the task yourself)

Walk the user through it one step at a time, waiting for "done" after each:

1. Open **claude.ai/code/routines** and click **New task → Set up manually**.
2. Name: `Claude Hello`. Instructions: `Reply with just: Hello. Do not use any tools.`
3. Pick **Haiku** in the model menu.
4. Trigger: **Schedule → Custom**. The box already shows their time zone. Replace the times
   after it with `20 <h1>,<h2>,<h3>,<h4> * * *` and check the English preview underneath
   shows the 4 times.
5. Repository: leave as **None**.
6. Under "Runs with", remove every connector.
7. Click **Create**, then **Run now** to test.

## Change, pause or remove

- **Different times:** redo step 2 with the new start time and update the existing task.
- **Pause:** disable the task. **Resume:** enable it.
- **Remove:** confirm with the user first. If you can't delete tasks from here, disable it
  and tell them to delete it at claude.ai/code/routines.

## Good to know (tell the user only if relevant)

- Needs a paid plan (Pro, Max, Team or Enterprise) with Claude Code on the web.
- If they've already hit their limit, a ping fails until the window resets. That's harmless.
- If they often use Claude late at night, that window may still be running at the first
  ping. Moving the pings later fixes it.
