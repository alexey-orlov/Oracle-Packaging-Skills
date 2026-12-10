#!/usr/bin/env bash
# pp_open_test.sh — does PowerPoint open this .pptx without asking to repair it, and
# what does it really look like?
#
#   pp_open_test.sh <deck.pptx> [<out.pdf>]
#
# Prints one verdict line: OPENS-CLEAN, NEEDS-REPAIR, TIMEOUT or NO-POWERPOINT, then
# the deck's name. With <out.pdf>, a clean deck is also exported to PDF by PowerPoint
# itself (true fonts and template backgrounds), and the line "PDF <path>" precedes it.
#
# Why the prompt is looked for first: PowerPoint lists a presentation by name even
# while its "found a problem with content" prompt is up. The prompt is modal: it
# swallows later open requests and makes a PDF export return with no file and no
# error. So a listed name counts only after the prompt was looked for and not found.
#
# macOS with an activated PowerPoint only. The script works on its own copy, cancels
# only the prompt its copy raised, closes only what it opened, and never touches
# another presentation. System Events needs the terminal's Accessibility permission.
set -u

DECK="${1:-}"; OUTPDF="${2:-}"
if [ -z "$DECK" ] || [ ! -f "$DECK" ]; then
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
fi
if [ ! -d "/Applications/Microsoft PowerPoint.app" ]; then
  echo "NO-POWERPOINT $(basename "$DECK")"
  exit 3
fi

QA="$HOME/Library/Containers/com.microsoft.Powerpoint/Data/Documents/qa"   # PowerPoint is sandboxed: its own container is always readable
NAME="qa-$(date +%H%M%S)-$$.pptx"
mkdir -p "$QA"
cp "$DECK" "$QA/$NAME"
open -g -a "Microsoft PowerPoint" "$QA/$NAME"   # never AppleScript `open`: it hangs and blocks later events

STATE="TIMEOUT"
QUIET=0
for _ in $(seq 1 30); do
  sleep 1.5
  D="$(perl -e 'alarm 20; exec @ARGV' osascript - "$NAME" <<'OSA' 2>/dev/null
on run argv
  set nm to item 1 of argv
  tell application "System Events" to tell process "Microsoft PowerPoint"
    repeat with w in (windows whose subrole is "AXDialog")
      set t to ""
      try
        set t to value of static text 1 of w
      end try
      if t contains nm then
        click button "Cancel" of w
        return "REPAIR"
      end if
    end repeat
  end tell
  return "none"
end run
OSA
)"
  if [ "$D" = "REPAIR" ]; then STATE="NEEDS-REPAIR"; break; fi
  if perl -e 'alarm 20; exec @ARGV' osascript -e 'tell application "Microsoft PowerPoint" to get name of presentations' 2>/dev/null | grep -q "$NAME"; then
    QUIET=$((QUIET + 1))
    if [ "$QUIET" -ge 3 ]; then STATE="OPENS-CLEAN"; break; fi
  fi
done

if [ "$STATE" = "OPENS-CLEAN" ]; then
  if [ -n "$OUTPDF" ]; then
    TMP="$QA/${NAME%.pptx}.pdf"
    perl -e 'alarm 280; exec @ARGV' osascript -e "with timeout of 270 seconds
tell application \"Microsoft PowerPoint\" to save presentation \"$NAME\" in (POSIX file \"$TMP\") as save as PDF
end timeout" >/dev/null 2>&1
    if [ -s "$TMP" ]; then cp "$TMP" "$OUTPDF"; echo "PDF $OUTPDF"; else echo "NO-PDF"; fi
    rm -f "$TMP"
  fi
  perl -e 'alarm 60; exec @ARGV' osascript -e "tell application \"Microsoft PowerPoint\" to close presentation \"$NAME\" saving no" >/dev/null 2>&1
fi
rm -f "$QA/$NAME"
echo "$STATE $(basename "$DECK")"
[ "$STATE" = "OPENS-CLEAN" ]
