#!/usr/bin/env -S bash -e

usage() {
  echo "USAGE: $(basename "$0") <YEAR> [<LANG>] <DAY>" 1>&2
  echo "If <LANG> is not provided, defaults to first subfolder in <YEAR>/" 1>&2
  error "$1"
}

error() {
  echo "ERROR: $1" >&2
  exit 1
}

cd "$( dirname "${BASH_SOURCE[0]}" )"

YEAR="$1"
LANG="$2"
DAY="$3"
if [ -z $3 ]; then
  if [ -z $2 ]; then
    # <DAY>
    YEAR="$(date +"%Y")"
    DAY="$1"
  else
    # <YEAR> <DAY>
    DAY="$2"
  fi
  LANG=$(ls "$YEAR" | head -1)
fi

[ -z $YEAR ] && usage 'Numeric argument YEAR is required'
[ -z $LANG ] && usage 'String argument LANG is required'
[ -z $DAY ] && usage 'Numeric argument DAY is required'
[[ $DAY == 0* ]] && usage "Numeric argument DAY should not start with 0: '$DAY'"
[[ $YEAR == 20?? ]] || usage "Numeric argument YEAR should be in format 20xx: '$YEAR'"
[[ $LANG == python ]] || [[ $LANG == jq ]] || [[ $LANG == apl ]] || [[ $LANG == lean ]] || usage "Unsupported language: '$LANG'"
which pandoc 2>&1 >/dev/null || error 'Requirement pandoc is not installed: Run "brew install pandoc"'

FOLDER="$YEAR/$LANG/day$( printf '%02d' "$DAY" )"
TEST_INPUT="input-test-1"
REAL_INPUT="input-real"
if [[ $LANG == lean ]]; then
  FOLDER="$YEAR/$LANG/Day$DAY"
  TEST_INPUT="input-test1.txt"
  REAL_INPUT="input.txt"
fi

if ! [[ -d "$FOLDER" ]]; then
  echo "Creating $FOLDER/"
  mkdir -p "$FOLDER"
fi

COOKIE="$( ./get-cookies.sh 'adventofcode.com' )"
PROBLEM_DESC_URL="https://adventofcode.com/$YEAR/day/$DAY"
CURL_ARGS="--connect-timeout 5 --max-time 5 -s"

echo -n "Getting problem description from $PROBLEM_DESC_URL ... "
PROBLEM_DESC="$(
  curl $CURL_ARGS -H "Cookie: $COOKIE" "$PROBLEM_DESC_URL" |
    pandoc -f html -t markdown |
    awk '$0~/^---|^## \\-\\--/ {p=1} $0~/^(If you like, you can|To play,|Both parts of this puzzle are complete)/ {p=0} p==1 && $0!~/Your puzzle answer was/ {print}'
)"
if [[ "$PROBLEM_DESC" != "" ]]; then
  echo 'found!'
  echo "Creating ${FOLDER}/README.md"
  (
    echo "$PROBLEM_DESC"
  ) > "${FOLDER}/README.md"
else
  echo 'NOT FOUND!'
fi

TEMPLATE_FILES="$( cd templates && ls $LANG-*.* 2>/dev/null )"
for TEMPLATE_FILE in $TEMPLATE_FILES; do
  SRC_FILE="templates/${TEMPLATE_FILE}"
  DST_FILE="${FOLDER}/${TEMPLATE_FILE#$LANG-}"
  echo "Copying $SRC_FILE to $DST_FILE"
  cp "$SRC_FILE" "$DST_FILE"
  sed -i '' "s/DayX/Day$DAY/g" "$DST_FILE"
done

LAKEFILE="$YEAR/$LANG/lakefile.toml"
if [[ $LANG == lean ]] && ! grep -q "\"day$DAY\"" "$LAKEFILE"; then
  echo "Adding day$DAY to $LAKEFILE"
  awk -v d="day$DAY" '/^defaultTargets/ {t=1} t && /^]/ {print "    \"" d "\","; t=0} {print}' "$LAKEFILE" > "$LAKEFILE.tmp"
  mv "$LAKEFILE.tmp" "$LAKEFILE"
  printf '\n[[lean_exe]]\nname = "day%s"\nroot = "Day%s.Main"\n' "$DAY" "$DAY" >> "$LAKEFILE"
fi

# TEMPLATE_FILE="$( ls templates/$LANG-template.* 2>/dev/null | head -1 )"
# MAIN_FILE="$( ls $FOLDER/main.* 2>/dev/null | head -1 )"
# if [[ $TEMPLATE_FILE != "" ]] && [[ $MAIN_FILE == "" ]]; then
#   TEMPLATE_FILE_EXT="${TEMPLATE_FILE##*.}"
#   MAIN_FILE="${FOLDER}/main.${TEMPLATE_FILE_EXT}"
#   echo "Copying $TEMPLATE_FILE to $MAIN_FILE"
#   cp "$TEMPLATE_FILE" "$MAIN_FILE"
# fi

if ! [[ -f "$FOLDER/$TEST_INPUT" ]]; then
  echo "Creating $FOLDER/$TEST_INPUT"
  touch "$FOLDER/$TEST_INPUT"
fi

if [[ $LANG != lean ]] && ! [[ -f "$FOLDER/__init__.py" ]]; then
  echo "Creating $FOLDER/__init__.py"
  touch "$FOLDER/__init__.py"
fi

echo "Pre-emptively creating $FOLDER/$REAL_INPUT"
PROBLEM_INPUT_URL="https://adventofcode.com/$YEAR/day/$DAY/input"
curl $CURL_ARGS -H "Cookie: $COOKIE" "$PROBLEM_INPUT_URL" > "$FOLDER/$REAL_INPUT"

echo "Waiting until it's time"
echo
DAY_PADDED="$( printf "%02d" "$DAY" )"
UNTIL="$( date -jf '%Y-%m-%d %H:%M:%S %z' "${YEAR}-12-${DAY_PADDED} 05:00:00 -0000" '+%s' )"
NOW="$( date '+%s' )"
while (( "$NOW" < "$UNTIL" )); do
  NOW="$( date '+%s' )"
  tput cuu1
  echo "$(( "$UNTIL" - "$NOW" )) seconds remaining ..."
  sleep .1
done

echo "Creating $FOLDER/$REAL_INPUT"
PROBLEM_INPUT_URL="https://adventofcode.com/$YEAR/day/$DAY/input"
while true; do
  curl $CURL_ARGS -H "Cookie: $COOKIE" "$PROBLEM_INPUT_URL" > "$FOLDER/$REAL_INPUT"
  if [[ "$(cat "$FOLDER/$REAL_INPUT")" != *"Please don't repeatedly request this endpoint"* ]]; then
    break
  fi
  echo "Endpoint not ready yet ..."
done

find "$FOLDER" | sort
