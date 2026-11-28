#!/usr/bin/env bash
# Sends "Hello" to Claude so a new 5-hour usage window starts right away.
# Add to crontab (crontab -e), e.g. 00:07, 05:07, 10:07, 15:07, 20:07 local time:
#   7 0,5,10,15,20 * * * /path/to/hello.sh
dir="$(cd "$(dirname "$0")" && pwd)"
log="$dir/hello.log"
export PATH="$HOME/.local/bin:/usr/local/bin:/opt/homebrew/bin:$PATH"
cd "$dir" || exit 1
reply="$(claude -p "Hello" --model haiku 2>&1)"
status=$([ $? -eq 0 ] && echo OK || echo FAILED)
echo "$(date '+%Y-%m-%d %H:%M')  $status  $(echo "$reply" | tr -s '\n\t ' ' ')" >> "$log"
tail -n 200 "$log" > "$log.tmp" && mv "$log.tmp" "$log"
