#!/usr/bin/env bash
set -u
shopt -s nullglob dotglob

if [ ! -d skills ]; then
  echo "check-skills: no skills directory here, run from the repository root" >&2
  exit 2
fi

fail=0
count=0
err() { fail=1; printf '%s\n' "$1" >&2; }

trim() {
  local s=$1
  s=${s#"${s%%[![:space:]]*}"}
  s=${s%"${s##*[![:space:]]}"}
  REPLY=$s
}

target_re='^\(([^()[:space:]]*)\)'
scheme_re='^[A-Za-z][A-Za-z0-9+.-]*:'
fence_re='^ {0,3}(`{3,}|~{3,})'
fence_close_re='^ {0,3}(`{3,}|~{3,})[[:space:]]*$'
blank_re='^[[:space:]]*$'

check_target() {
  local target=$1 path
  case $target in '#'* | /*) return ;; esac
  [[ $target =~ $scheme_re ]] && return
  path=${target%%#*}
  if [ ! -e "$dir/$path" ]; then
    err "$file: link target '$target' does not exist at $dir/$path"
  fi
}

# A link counts only when its "](" closes a "[" opened in the same paragraph, outside a code span.
scan_links() {
  local LC_ALL=C
  local t=$1 i=0 j n m depth=0 found
  local len=${#t}
  while [ "$i" -lt "$len" ]; do
    case ${t:i:1} in
      \\)
        i=$((i + 2))
        continue
        ;;
      '`')
        n=1
        while [ "${t:i+n:1}" = '`' ]; do n=$((n + 1)); done
        j=$((i + n))
        found=0
        while [ "$j" -lt "$len" ]; do
          if [ "${t:j:1}" = '`' ]; then
            m=1
            while [ "${t:j+m:1}" = '`' ]; do m=$((m + 1)); done
            j=$((j + m))
            if [ "$m" -eq "$n" ]; then found=1; break; fi
            continue
          fi
          [ "${t:j:2}" = $'\n\n' ] && break
          j=$((j + 1))
        done
        if [ "$found" -eq 1 ]; then i=$j; else i=$((i + n)); fi
        continue
        ;;
      $'\n')
        [ "${t:i+1:1}" = $'\n' ] && depth=0
        ;;
      '[')
        depth=$((depth + 1))
        ;;
      ']')
        if [ "$depth" -gt 0 ]; then
          depth=$((depth - 1))
          if [[ ${t:i+1} =~ $target_re ]]; then
            check_target "${BASH_REMATCH[1]}"
            i=$((i + ${#BASH_REMATCH[0]}))
          fi
        fi
        ;;
    esac
    i=$((i + 1))
  done
}

for file in skills/*/SKILL.md; do
  count=$((count + 1))
  dir=${file%/SKILL.md}
  skill=${dir#skills/}

  if [ ! -r "$file" ]; then
    err "$file: cannot be read"
    continue
  fi

  fences=0
  has_name=0
  has_desc=0
  name=
  desc=
  while IFS= read -r line || [ -n "$line" ]; do
    if [ "$line" = '---' ]; then
      fences=$((fences + 1))
      [ "$fences" -eq 2 ] && break
      continue
    fi
    [ "$fences" -eq 1 ] || continue
    case $line in
      name:*)
        if [ "$has_name" -eq 0 ]; then trim "${line#name:}"; name=$REPLY; has_name=1; fi ;;
      description:*)
        if [ "$has_desc" -eq 0 ]; then trim "${line#description:}"; desc=$REPLY; has_desc=1; fi ;;
    esac
  done <"$file"

  if [ "$fences" -lt 2 ]; then
    err "$file: no frontmatter block between two '---' lines"
  else
    if [ "$has_name" -eq 0 ]; then
      err "$file: name is missing"
    elif [ "$name" != "$skill" ]; then
      err "$file: name '$name' does not match directory '$skill'"
    fi

    if [ "$has_desc" -eq 0 ]; then
      err "$file: description is missing"
    else
      # Dropping UTF-8 continuation bytes leaves one byte per character in any locale.
      chars=$(printf '%s' "$desc" | LC_ALL=C tr -d '\200-\277' | wc -c)
      chars=$((chars))
      if [ "$chars" -lt 1 ]; then
        err "$file: description is empty"
      elif [ "$chars" -gt 1024 ]; then
        err "$file: description is $chars characters, the limit is 1024"
      fi
    fi
  fi

  text=
  fence=
  while IFS= read -r line || [ -n "$line" ]; do
    if [ -n "$fence" ]; then
      if [[ $line =~ $fence_close_re ]] && [ "${BASH_REMATCH[1]:0:1}" = "${fence:0:1}" ] &&
        [ "${#BASH_REMATCH[1]}" -ge "${#fence}" ]; then
        fence=
      fi
      line=
    elif [[ $line =~ $fence_re ]]; then
      fence=${BASH_REMATCH[1]}
      line=
    elif [[ $line =~ $blank_re ]]; then
      line=
    fi
    text+=$line$'\n'
  done <"$file"
  scan_links "$text"
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "checked $count skills"
