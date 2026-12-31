# shellcheck shell=bash
# same <jq filter> <file>...: every file is a JSON object, the filter gives a
# value in each, and the values are equal. The caller defines fail.
same() {
  filter="$1"
  shift
  values=""
  for file in "$@"; do
    # A missing or empty file gives no value, and no value must not count as agreement.
    value="$(jq -ceS "select(type == \"object\") | $filter | select(. != null and . != {} and . != [])" "$file" 2>/dev/null)" ||
      { fail "$file has no value for $filter"; return; }
    values="$values$value"$'\n'
  done
  [ "$(printf '%s' "$values" | sort -u | wc -l)" -eq 1 ] || fail "$filter is not the same in: $*"
}
