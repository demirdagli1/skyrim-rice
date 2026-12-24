#!/usr/bin/env bash
# Skyrim rice: new-terminal greeting. A quote, a word of power, date and weather.
s=$'\e[38;2;185;199;214m'; d=$'\e[38;2;110;124;140m'; t=$'\e[38;2;229;224;213m'; i=$'\e[3m'; r=$'\e[0m'

q=("Hey, you. You're finally awake.|Ralof"
   "I used to be an adventurer like you, then I took an arrow in the knee.|Guard"
   "Skyrim belongs to the Nords!|Ulfric"
   "The dragons have returned.|Delphine"
   "There are those waiting for you in Sovngarde.|Paarthurnax"
   "A mountain sleeps inside every dragon.|Arngeir"
   "Buckle your sword; the road is long and the night is cold.|Traveller"
   "Wisdom is learned through patience, and patience through winter.|Greybeard"
   "A bard's song outlives an army's sword.|Bards College")
w=("FUS|Force" "RO|Balance" "DAH|Push" "YOL|Fire" "TOOR|Inferno" "SHUL|Sun" "FO|Frost" "KRAH|Cold" "DIIN|Freeze"
   "WULD|Whirlwind" "NAH|Fury" "KEST|Tempest" "LAAS|Life" "YAH|Seek" "NIR|Hunt" "TIID|Time" "KLO|Sand" "UL|Eternity"
   "ZUN|Weapon" "HAAL|Hand" "VIIK|Defeat" "FEIM|Fade" "ZII|Spirit" "GRON|Bind" "OD|Snow" "AH|Hunter" "VIING|Wing")
pick=${q[RANDOM % ${#q[@]}]}; quote=${pick%%|*}; who=${pick##*|}
word=${w[RANDOM % ${#w[@]}]}

# location from ~/.config/skyrim-rice/location.json ({"city":..,"lat":..,"lon":..}), Oslo if missing
read -r city lat lon < <(python3 -c 'import json,os
try: d=json.load(open(os.path.expanduser("~/.config/skyrim-rice/location.json")))
except Exception: d={}
print(d.get("city","Oslo").replace(" ","_"), d.get("lat",59.91), d.get("lon",10.75))' 2>/dev/null || echo "Oslo 59.91 10.75")
city=${city//_/ }

# weather: cached for 30 min, refreshed in the background so the prompt never waits
c=~/.cache/skyrim-rice/weather.txt; mkdir -p "${c%/*}"
if [[ ! -s $c || $(( $(date +%s) - $(stat -c %Y "$c") )) -gt 1800 ]]; then
    ( curl -s -m 4 "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,weather_code" |
      python3 -c 'import json,sys
d=json.load(sys.stdin)["current"]; c=d["weather_code"]
n={0:"Clear",1:"Mostly clear",2:"Partly cloudy",3:"Overcast",45:"Fog",48:"Freezing fog",51:"Drizzle",53:"Drizzle",55:"Heavy drizzle",
61:"Light rain",63:"Rain",65:"Heavy rain",71:"Light snow",73:"Snow",75:"Heavy snow",80:"Showers",81:"Showers",82:"Violent showers",95:"Thunderstorm"}.get(c,"")
t=round(d["temperature_2m"]); print(f"{t}° {n}")' > "$c.tmp" 2>/dev/null && mv "$c.tmp" "$c" ) >/dev/null 2>&1 &
    disown 2>/dev/null
fi
wx=$(cat "$c" 2>/dev/null)
day=$(LC_TIME=en_GB.UTF-8 date '+%A, %-d %B')

line='─────────────────────'
printf '\n  %s◆ %s %s✦%s %s ◆%s\n' "$d" "$line" "$s" "$d" "$line" "$r"
printf '    %s%s“%s”%s\n' "$t" "$i" "$quote" "$r"
printf '    %s— %s%s\n\n' "$d" "$who" "$r"
printf '    %sThu’um  %s%s%s  ·  %s%s\n' "$d" "$s" "${word%%|*}" "$d" "${word##*|}" "$r"
printf '    %s%s%s%s\n' "$d" "$day" "${wx:+  ·  $city $wx}" "$r"
printf '  %s◆ %s───%s ◆%s\n\n' "$d" "$line" "$line" "$r"
