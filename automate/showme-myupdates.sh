#!/bin/bash
DAYSAGO=${DAYSAGO:-2}
FROMEMAIL=${FROMEMAIL:-me@my.com}
TOEMAIL=${TOEMAIL:-me@my.com}
SMTP_HOST=${SMTP_HOST:-localhost}
SMTP_PORT=${SMTP_PORT:-1025}

# Use fold to wrap long lines (SMTP limit is 998 chars per line)
./changelog.py -g apps -d $DAYSAGO -o html | fold -w 900 | swaks --to $TOEMAIL --from $FROMEMAIL --server $SMTP_HOST:$SMTP_PORT --header "Subject: Apps Changelog" --header "Content-Type: text/html; charset=UTF-8" --body -

./changelog.py -g ai -d $DAYSAGO -o html | fold -w 900 | swaks --to $TOEMAIL --from $FROMEMAIL --server $SMTP_HOST:$SMTP_PORT --header "Subject: AI Changelog" --header "Content-Type: text/html; charset=UTF-8" --body -

./changelog.py -g gemini-cli -d $DAYSAGO -o html | fold -w 900 | swaks --to $TOEMAIL --from $FROMEMAIL --server $SMTP_HOST:$SMTP_PORT --header "Subject: Gemini CLI" --header "Content-Type: text/html; charset=UTF-8" --body -

./changelog.py -g gke -d $DAYSAGO -o html | fold -w 900 | swaks --to $TOEMAIL --from $FROMEMAIL --server $SMTP_HOST:$SMTP_PORT --header "Subject: Gemini CLI" --header "Content-Type: text/html; charset=UTF-8" --body -

./changelog.py -g firebase -d $DAYSAGO -o html | fold -w 900 | swaks --to $TOEMAIL --from $FROMEMAIL --server $SMTP_HOST:$SMTP_PORT --header "Subject: Gemini CLI" --header "Content-Type: text/html; charset=UTF-8" --body -

./changelog.py --blogs -d $DAYSAGO -o html | fold -w 900 | swaks --to $TOEMAIL --from $FROMEMAIL --server $SMTP_HOST:$SMTP_PORT --header "Subject: Blogs" --header "Content-Type: text/html; charset=UTF-8" --body -
