#!/bin/bash
DAYSAGO=${DAYSAGO:-2}
FROMEMAIL=${FROMEMAIL:-me@my.com}
TOEMAIL=${TOEMAIL:-me@my.com}
SMTP_HOST=${SMTP_HOST:-localhost}
SMTP_PORT=${SMTP_PORT:-1025}

send_if_has_notes() {
  local subject="$1"
  shift
  local html
  html=$(./changelog.py "$@" -d $DAYSAGO -o html)
  if echo "$html" | grep -q "No Release Notes Found"; then
    echo "Skipping '$subject' - no release notes found"
    return
  fi
  echo "$html" | fold -w 900 | swaks --to $TOEMAIL --from $FROMEMAIL --server $SMTP_HOST:$SMTP_PORT --header "Subject: $subject" --header "Content-Type: text/html; charset=UTF-8" --body -
}

send_if_has_notes "Apps Changelog" -g apps
send_if_has_notes "AI Changelog" -g ai
send_if_has_notes "GKE" -g gke
send_if_has_notes "Blogs" --blogs

#send_if_has_notes "Gemini CLI" -g gemini-cli
#send_if_has_notes "firebase" -g firebase
