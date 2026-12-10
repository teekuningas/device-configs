#!/bin/sh
# Post-deploy check for miaucloud. Expected codes are what the site returns when
# it is healthy — 400 means PostgREST is rejecting an
# unauthenticated request (correct), 302 is Logto's admin redirect.
check() {
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "https://$1/" 2>/dev/null)
  if [ "$code" = "$2" ]; then printf '  ok    %-34s %s\n' "$1" "$code"
  else printf '  FAIL  %-34s got %s, expected %s\n' "$1" "${code:-none}" "$2"; fi
}
check_redirect() {
  result=$(curl -s -o /dev/null -w '%{http_code} %{redirect_url}' --max-time 10 "https://$1$2")
  if [ "$result" = "308 https://$3$2" ]; then printf '  ok    %-34s %s\n' "$1" "$result"
  else printf '  FAIL  %-34s got %s, expected 308 https://%s%s\n' "$1" "${result:-none}" "$3" "$2"; fi
}
echo "teekuningas.net"
check teekuningas.net                 200
check www.teekuningas.net             200
check meggie.teekuningas.net          200
check vaatteet.teekuningas.net        200
check clothinv-postgrest.teekuningas.net 400
check soitbegins.teekuningas.net      200
check auth-api.teekuningas.net        302
check auth-ui.teekuningas.net         302
check kingofsweden.info               200
check raven.teekuningas.net           200
echo "suvannossa.fi"
check_redirect suvannossa.fi          '/index.html?check=1' www.suvannossa.fi
check www.suvannossa.fi               200
check pallo.suvannossa.fi             200
check sartre.suvannossa.fi            200
check imdb.suvannossa.fi              200
check luonto.suvannossa.fi            200
check roolipeli.suvannossa.fi         200
