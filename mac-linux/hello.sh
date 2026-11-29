#!/usr/bin/env bash
# Sends "Hello" to Claude so a new 5-hour usage window starts right away.
# Add to crontab (crontab -e), e.g. 00:20, 05:20, 10:20, 15:20 local time:
#   20 0,5,10,15 * * * /path/to/hello.sh
dir="$(cd "$(dirname "$0")" && pwd)"
log="$dir/hello.log"
export PATH="$HOME/.local/bin:/usr/local/bin:/opt/homebrew/bin:$PATH"
cd "$dir" || exit 1
reply="$(claude -p "Hello" --model haiku 2>&1)"
status=$([ $? -eq 0 ] && echo OK || echo FAILED)
echo "$(date '+%Y-%m-%d %H:%M')  $status  $(echo "$reply" | tr -s '\n\t ' ' ')" >> "$log"
tail -n 200 "$log" > "$log.tmp" && mv "$log.tmp" "$log"
