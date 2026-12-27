#!/usr/bin/env bash
# Run the three fixed-offset launchers with a stand-in executable and empty input.
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
export SIM_FILE="$tmp/input file.sim" STARCCM_PATH="$tmp/fake solver"
touch "$SIM_FILE"
echo sentinel > altogether.java
cat > "$STARCCM_PATH" <<'FAKE'
#!/usr/bin/env bash
set -eu
[[ $1 == -batch && -r $2 && $2 != altogether.java && $3 == -np && -f $6 ]]
[[ -n $OFFSET && -n $VELOCITY && -n $FREQUENCY && -d $OUTPUT_DIR ]]
echo "$OFFSET $VELOCITY $FREQUENCY $4" >> calls
exit "${STATUS:-0}"
FAKE
chmod +x "$STARCCM_PATH"
for script in "$root"/cases/*/*0.*sh; do
    : > calls
    bash "$script" >/dev/null
    case "$script" in
        *0.06.sh) expected=8 ;;
        *) expected=9 ;;
    esac
    [[ $(sort -u calls | wc -l) -eq $expected ]]
    [[ $(cat altogether.java) == sentinel ]]
    : > calls
    status=0
    STATUS=7 bash "$script" >/dev/null || status=$?
    [[ $status == 7 && $(wc -l < calls) -eq 1 ]]
done
