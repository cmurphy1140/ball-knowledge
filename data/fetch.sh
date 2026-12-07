#!/usr/bin/env bash
# Download the nflverse files the data build reads, into data/raw/. Re-run during the season to refresh.
set -euo pipefail
cd "$(dirname "$0")"
BASE=https://github.com/nflverse/nflverse-data/releases/download
FIRST=2014
CURRENT_YEAR=$(date +%Y)
LAST=${1:-$CURRENT_YEAR}
mkdir -p raw/snaps raw/rosters raw/players raw/stats raw/sched

fetch_year() {
  local y="$1"
  local tmp_snaps="raw/snaps/snap_counts_$y.csv.tmp"
  local tmp_rosters="raw/rosters/roster_$y.csv.tmp"
  local tmp_stats="raw/stats/week_$y.csv.tmp"
  if curl -fsSL -o "$tmp_snaps" "$BASE/snap_counts/snap_counts_$y.csv" \
    && curl -fsSL -o "$tmp_rosters" "$BASE/rosters/roster_$y.csv" \
    && curl -fsSL -o "$tmp_stats" "$BASE/stats_player/stats_player_week_$y.csv"; then
    mv "$tmp_snaps" "raw/snaps/snap_counts_$y.csv"
    mv "$tmp_rosters" "raw/rosters/roster_$y.csv"
    mv "$tmp_stats" "raw/stats/week_$y.csv"
    return 0
  fi
  rm -f "$tmp_snaps" "$tmp_rosters" "$tmp_stats"
  return 1
}

FETCHED_LAST=""
for y in $(seq "$FIRST" "$LAST"); do
  if fetch_year "$y"; then
    FETCHED_LAST="$y"
  elif [ "$y" -ge "$CURRENT_YEAR" ]; then
    echo "Skipping $y (nflverse season files not published yet)" >&2
  else
    echo "Failed to fetch required season $y" >&2
    exit 1
  fi
done

if [ -z "$FETCHED_LAST" ]; then
  echo "No seasons fetched between $FIRST and $LAST" >&2
  exit 1
fi

curl -fsSL -o raw/players/players.csv "$BASE/players/players.csv"
curl -fsSL -o raw/sched/games.csv "$BASE/schedules/games.csv"
echo "Fetched $FIRST-$FETCHED_LAST into data/raw/"
