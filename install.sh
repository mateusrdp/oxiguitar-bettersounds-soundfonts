#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Mateus Rocha de Paula and the OxiGuitar contributors
#
# Installs OxiGuitar's recommended sound sets (see README.md). Works with the
# bash that ships with macOS (3.2). Nothing is downloaded before you have
# seen what and from where and said yes; every file is checked against the
# SHA-256 in sets.txt and a file that does not match is thrown away.
set -eu

here="$(cd "$(dirname "$0")" && pwd)"
sets_file="${OXIGUITAR_SETS_FILE:-$here/sets.txt}"

usage() {
    cat <<'TXT'
Usage: install.sh [options]

  --list           show the sound sets and exit
  --sets A,B,...   install these sets, "default" (those marked * in --list) or
                   "all"; without it, you are asked
  --dir DIR        install into DIR (default: your OxiGuitar soundfonts folder,
                   and OxiGuitar's Flatpak's own when that is installed)
  --system         install for every user, into /usr/share/oxiguitar/soundfonts
  --patches WHICH  "all" also installs every other instrument ("patch") a set has;
                   "recommended" only the one it recommends; without it, you
                   are asked for each set that has others (--yes: recommended)
  --yes            do not ask for confirmation (installs the default sets
                   unless --sets)
  --uninstall      remove the named sets instead (needs --sets)
  --help           this text
TXT
}

die() { echo "install.sh: $*" >&2; exit 1; }

list=0 want="" dir="" system=0 yes=0 remove=0 patches=""
while [ $# -gt 0 ]; do
    case "$1" in
        --list) list=1 ;;
        --sets) [ $# -ge 2 ] || die "--sets needs a value"; want="$2"; shift ;;
        --dir) [ $# -ge 2 ] || die "--dir needs a value"; dir="$2"; shift ;;
        --system) system=1 ;;
        --patches) [ $# -ge 2 ] || die "--patches needs a value"; patches="$2"; shift ;;
        --yes|-y) yes=1 ;;
        --uninstall) remove=1 ;;
        --help|-h) usage; exit 0 ;;
        *) usage >&2; die "unknown option: $1" ;;
    esac
    shift
done

[ -f "$sets_file" ] || die "cannot find $sets_file"
case "$patches" in ""|all|recommended) ;; *) die "--patches takes all or recommended" ;; esac

field() { awk -F'|' -v id="$1" -v n="$2" '$1 == "set" && $2 == id { print $n }' "$sets_file"; }
all_ids() { awk -F'|' '$1 == "set" { print $2 }' "$sets_file"; }
# The sets installed when none is named (marked 1 in sets.txt).
default_ids() { awk -F'|' '$1 == "set" && $11 == 1 { print $2 }' "$sets_file"; }
mark() { [ "$(field "$1" 11)" = 1 ] && echo "*" || echo " "; }
# A set's place among the sets of its role, in sets.txt's order, which the
# MIDI plugin plays the first of where nothing is picked (its drum kits).
order() {
    awk -F'|' -v id="$1" -v role="$(field "$1" 4)" '$1 == "set" && $4 == role { if ($2 == id) { print n + 0; exit } n++ }' "$sets_file"
}
hosts() {
    awk -F'|' -v id="$1" '$1 == "file" && $2 == id { print $5 }' "$sets_file" |
        sed -e 's#^[a-z]*://##' -e 's#/.*##' | sort -u | tr '\n' ' ' | sed 's/ $//'
}
mb() { awk -v b="$1" 'BEGIN { printf "%.1f MB", b / 1000000 }'; }
# How many other instruments (patches) a set has, and how many bytes they add.
extra_files() { awk -F'|' -v id="$1" '$1 == "extra" && $2 == id { print $3 }' "$sets_file"; }
extra_bytes() { awk -F'|' -v id="$1" '$1 == "extra" && $2 == id { print $4 }' "$sets_file"; }
patch_count() { awk -F'|' -v id="$1" '$1 == "patch" && $2 == id { n++ } END { print n + 0 }' "$sets_file"; }

if [ "$list" = 1 ]; then
    printf '  %-24s %-10s %-14s %s\n' "SET" "SIZE" "LICENCE" "CREDIT"
    for id in $(all_ids); do
        printf '%s %-24s %-10s %-14s %s\n' "$(mark "$id")" "$id" "$(mb "$(field "$id" 9)")" "$(field "$id" 5)" "$(field "$id" 6)"
    done
    echo
    echo "* installed by default (--yes, or Enter at the question)"
    exit 0
fi

dir_given=0
[ -z "$dir" ] || dir_given=1
if [ -z "$dir" ]; then
    if [ "$system" = 1 ]; then
        dir="/usr/share/oxiguitar/soundfonts"
    elif [ -n "${OXIGUITAR_HOME:-}" ]; then
        dir="$OXIGUITAR_HOME/soundfonts"
    elif [ "$(uname -s)" = Darwin ]; then
        dir="$HOME/Library/Application Support/OxiGuitar/soundfonts"
    else
        dir="${XDG_DATA_HOME:-$HOME/.local/share}/oxiguitar/soundfonts"
    fi
fi

# OxiGuitar's Flatpak sees only its own folders (~/.var/app/ID/data), not
# the one above or the system's, so when it is installed its soundfonts
# folder gets the sets too (Mateus, 9 Nov 2026): hard-linked to the first
# copy where it can, so they take no more room. Without OxiGuitar installed
# any other way (no program, no folder yet), only the Flatpak's folder.
flatpak_id=io.github.mateusrdp.OxiGuitar
also=""
if [ "$dir_given" = 0 ] && [ "$system" = 0 ] && [ -z "${OXIGUITAR_HOME:-}" ] && [ "$(uname -s)" != Darwin ]; then
    if [ -d "$HOME/.var/app/$flatpak_id" ] ||
        { command -v flatpak >/dev/null 2>&1 && flatpak info "$flatpak_id" >/dev/null 2>&1; }; then
        flatpak_dir="$HOME/.var/app/$flatpak_id/data/oxiguitar/soundfonts"
        if [ -d "$dir" ] || command -v oxiguitar >/dev/null 2>&1 || command -v oxiguitar-x11 >/dev/null 2>&1; then
            also="$flatpak_dir"
        else
            dir="$flatpak_dir"
        fi
    fi
fi

# Which sets.
if [ -z "$want" ]; then
    if [ "$yes" = 1 ]; then
        want=default
    elif [ "$remove" = 1 ]; then
        die "say which sets to remove with --sets (see --list)"
    else
        echo "OxiGuitar sound sets:"
        echo
        for id in $(all_ids); do
            printf '%s %-24s %-10s %s\n' "$(mark "$id")" "$id" "$(mb "$(field "$id" 9)")" "$(field "$id" 5)"
        done
        echo
        echo "* installed by default. The drum kits are sm-drums, naked-drums and drums"
        echo "  (the MuldjordKit): install any of them; OxiGuitar plays the first one here."
        echo
        printf 'Which sets? Names separated by commas, "default" or "all" [default]: '
        read -r want || want=""
        [ -n "$want" ] || want=default
    fi
fi
if [ "$want" = all ]; then
    chosen="$(all_ids)"
elif [ "$want" = default ]; then
    chosen="$(default_ids)"
else
    chosen=""
    oldifs="$IFS"; IFS=','
    for id in $want; do
        id="$(echo "$id" | tr -d ' ')"
        [ -n "$(field "$id" 2)" ] || { IFS="$oldifs"; die "no such set: $id (see --list)"; }
        chosen="$chosen
$id"
    done
    IFS="$oldifs"
fi

confirm() {
    [ "$yes" = 1 ] && return 0
    printf '%s [y/N] ' "$1"
    read -r answer || answer=""
    case "$answer" in y|Y|yes|YES|Yes) return 0 ;; *) return 1 ;; esac
}

# Nothing in sets.txt may write outside a set's folder or reach anything
# but a web address (or an archive's member): a sets file given through
# OXIGUITAR_SETS_FILE is checked as sets.txt is when it is made.
unsafe="$(awk -F'|' '$1 == "file" {
        p = $6; u = $5
        if (p == "" || p ~ /^\// || p ~ /(^|\/)\.\.(\/|$)/ || p ~ /\/\// || p ~ /[\001-\037\177"\\]/ ||
            !(u ~ /^https:\/\// || u ~ /^file:\/\// || u ~ /^archive:/) || u ~ /[\001-\037\177"\\]/) { print $2 ": " p; exit }
    }
    $1 == "archive" && (!($5 ~ /^https:\/\// || $5 ~ /^file:\/\//) || $5 ~ /[\001-\037\177"\\]/) { print $2 ": " $5; exit }' "$sets_file")"
[ -z "$unsafe" ] || die "$sets_file has an unsafe path or address ($unsafe); nothing was installed"

if [ "$remove" = 1 ]; then
    echo "This removes, from $dir:"
    [ -z "$also" ] || echo "(and from OxiGuitar's Flatpak, $also)"
    for id in $chosen; do echo "  $id"; done
    confirm "Remove them?" || { echo "Nothing removed."; exit 0; }
    for id in $chosen; do
        # Only a folder this installer made (it holds oxiguitar-set.json).
        if [ -f "$dir/$id/oxiguitar-set.json" ]; then rm -rf "${dir:?}/$id"; echo "removed $id"; else echo "$id: not installed"; fi
        if [ -n "$also" ] && [ -f "$also/$id/oxiguitar-set.json" ]; then
            rm -rf "${also:?}/$id"; echo "removed $id from the Flatpak's folder"
        fi
    done
    exit 0
fi

# Which sets also get their other patches: those with some, when asked for
# all of them (--patches all), or when you say yes to the question; never
# under --yes alone (the recommended instrument is what most people want).
with_extra=" "
for id in $chosen; do
    [ -n "$(extra_files "$id")" ] || continue
    others=$(( $(patch_count "$id") - 1 ))
    if [ "$patches" = all ]; then
        with_extra="$with_extra$id "
    elif [ -z "$patches" ] && [ "$yes" != 1 ]; then
        printf '%s has %s other patches (+%s). Install them all, or only the recommended one? [a/R] ' \
            "$id" "$others" "$(mb "$(extra_bytes "$id")")"
        read -r answer || answer=""
        case "$answer" in a|A|all|All|ALL) with_extra="$with_extra$id " ;; esac
    fi
done

# What will happen, before anything does.
total=0
echo "These sets will be installed into:"
echo "  $dir"
if [ -n "$also" ]; then
    echo "and, for OxiGuitar's Flatpak, which sees only its own folder, into:"
    echo "  $also"
fi
echo
for id in $chosen; do
    size="$(field "$id" 9)"
    more=""
    case "$with_extra" in *" $id "*) size=$((size + $(extra_bytes "$id"))); more=", with its $(( $(patch_count "$id") - 1 )) other patches" ;; esac
    total=$((total + size))
    echo "  $id: $(mb "$size")$more, $(field "$id" 5), $(field "$id" 6)"
    echo "      from $(hosts "$id")"
    notice="$(field "$id" 10)"
    [ -z "$notice" ] || echo "      the licence asks for this credit: $notice"
done
echo
echo "Total download: $(mb "$total") at most (files already here are not fetched again)."
confirm "Download and install?" || { echo "Nothing downloaded."; exit 0; }

if command -v sha256sum >/dev/null 2>&1; then
    sha256() { sha256sum "$1" | awk '{ print $1 }'; }
elif command -v shasum >/dev/null 2>&1; then
    sha256() { shasum -a 256 "$1" | awk '{ print $1 }'; }
elif command -v openssl >/dev/null 2>&1; then
    sha256() { openssl dgst -sha256 "$1" | awk '{ print $NF }'; }
else
    die "need sha256sum, shasum or openssl to check the downloads"
fi

fetch() { # URL FILE
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL --retry 3 --connect-timeout 20 -o "$2" "$1" </dev/null
    elif command -v wget >/dev/null 2>&1; then
        wget -q -t 3 -O "$2" "$1" </dev/null
    else
        die "need curl or wget"
    fi
}

# check_ok SUMS: given lines "sum  path", prints the paths whose file is there
# and has that sum. The files go through one program, for the sums only: its
# own words ("OK", "FAILED") are translated in some languages, so they are
# never read.
if command -v sha256sum >/dev/null 2>&1; then
    hash_many() { LC_ALL=C xargs -0 sha256sum 2>/dev/null; }
elif command -v shasum >/dev/null 2>&1; then
    hash_many() { LC_ALL=C xargs -0 shasum -a 256 2>/dev/null; }
else
    hash_many() {
        local p
        while IFS= read -r -d '' p; do
            [ -f "$p" ] && printf '%s  %s\n' "$(sha256 "$p")" "$p"
        done
        return 0
    }
fi
check_ok() {
    [ -s "$1" ] || return 0
    sed 's/^[^ ]*  //' "$1" | tr '\n' '\0' | { hash_many || true; } | awk -v sums="$1" '
        BEGIN {
            while ((getline l < sums) > 0) { want[substr(l, 67)] = substr(l, 1, 64) }
        }
        substr($0, 1, 1) != "\\" && substr($0, 67) in want && substr($0, 1, 64) == want[substr($0, 67)] { print substr($0, 67) }'
}

# download_files LIST DIR TOTAL HERE: fetch the files LIST names (file lines of
# sets.txt) into DIR, then check all of them at once and throw away any that
# is not right (a file cut short is caught the same way, by its sum, the next
# time the installer runs). With curl, OXIGUITAR_JOBS (8) downloads run at
# once, each one program fetching many files over one connection; without
# it, one file after another.
download_files() {
    local list="$1" base="$2" total="$3" here="$4" jobs="${OXIGUITAR_JOBS:-8}" count w pids pid failed=0 cfg before cbase
    mkdir -p "$base"
    count="$(wc -l < "$list" | tr -d ' ')"
    case "$jobs" in ''|*[!0-9]*|0) jobs=8 ;; esac
    [ "$jobs" -le "$count" ] || jobs="$count"
    awk -F'|' -v d="$base" '{ r = $6; sub(/[^\/]*$/, "", r); print d "/" r }' "$list" | sort -u | while IFS= read -r folder; do mkdir -p "$folder"; done
    before="$(find "$base" -type f ! -name '.oxiguitar-*' | wc -l | tr -d ' ')"
    # curl on Windows is not a Git Bash program: it converts the paths it is
    # given as arguments but not those it reads from a config file.
    cbase="$base"
    if command -v cygpath >/dev/null 2>&1; then cbase="$(cygpath -m "$base")"; fi
    if command -v curl >/dev/null 2>&1; then
        pids=""
        for w in $(seq 1 "$jobs"); do
            cfg="$base/.oxiguitar-curl.$$.$w"
            awk -F'|' -v w="$w" -v j="$jobs" -v d="$cbase" 'NR % j == w % j { printf "url = \"%s\"\noutput = \"%s/%s\"\n", $5, d, $6 }' "$list" > "$cfg"
            curl -fsSL --retry 3 --connect-timeout 20 --create-dirs -K "$cfg" </dev/null &
            pids="$pids $!"
        done
        while :; do
            local alive=0 now
            for pid in $pids; do kill -0 "$pid" 2>/dev/null && alive=1; done
            now="$(find "$base" -type f ! -name '.oxiguitar-*' | wc -l | tr -d ' ')"
            printf '\r  %d/%d' "$((here + now - before))" "$total"
            [ "$alive" = 1 ] || break
            sleep 1
        done
        for pid in $pids; do wait "$pid" || failed=1; done
        rm -f "$base"/.oxiguitar-curl."$$".*
    else
        local n=0 url rel
        while IFS='|' read -r _ _ _ _ url rel _; do
            n=$((n + 1))
            printf '\r  %d/%d' "$((here + n))" "$total"
            mkdir -p "$(dirname "$base/$rel")"
            fetch "$url" "$base/$rel" || { failed=1; rm -f "$base/$rel"; }
        done < "$list"
    fi
    # Checked as a whole; what is not right is thrown away, and the first of
    # those stops everything.
    local sums="$base/.oxiguitar-partsums.$$" bad
    awk -F'|' -v d="$base" '{ print $3 "  " d "/" $6 }' "$list" > "$sums"
    check_ok "$sums" > "$sums.ok"
    bad="$(awk -F'|' -v d="$base" -v okfile="$sums.ok" '
        BEGIN { while ((getline l < okfile) > 0) ok[l] = 1 }
        !((d "/" $6) in ok) { print $6 }' "$list")"
    rm -f "$sums" "$sums.ok"
    echo
    if [ -n "$bad" ]; then
        local first
        first="$(printf '%s\n' "$bad" | head -n 1)"
        printf '%s\n' "$bad" | while IFS= read -r rel; do rm -f -- "$base/$rel"; done
        if [ "$failed" = 1 ]; then
            die "could not download $first (and maybe others); what came is kept, run it again"
        fi
        die "$first does not match the checksum in sets.txt; it was thrown away. Nothing from it is installed."
    fi
}

json_escape() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

mkdir -p "$dir"
for id in $chosen; do
    set_dir="$dir/$id"
    echo "== $id"
    # A folder this installer made earlier (it holds oxiguitar-set.json) is
    # its own: whatever an older version of the set left there is removed
    # below, once the new files are in.
    owned=0
    [ -f "$set_dir/oxiguitar-set.json" ] && owned=1
    withall=0
    case "$with_extra" in *" $id "*) withall=1 ;; esac
    # The file lines of this set, read from a copy so the loop can fetch.
    list_file="$dir/.oxiguitar-files.$$"
    awk -F'|' -v id="$id" -v all="$withall" '$1 == "file" && $2 == id && ($7 != "extra" || all == 1)' "$sets_file" > "$list_file"
    total_files="$(wc -l < "$list_file" | tr -d ' ')"
    pending="$dir/.oxiguitar-pending.$$"
    : > "$pending"
    # Thousands of small files: starting a program for each one is what takes
    # the time, not the download. So what is already here is checked in one
    # pass, what is missing is fetched by several downloads at once, each
    # reusing its connection for many files, and what came is checked in one
    # pass again.
    sums="$dir/.oxiguitar-sums.$$"
    awk -F'|' -v d="$set_dir" '{ print $3 "  " d "/" $6 }' "$list_file" > "$sums"
    check_ok "$sums" > "$sums.ok"
    todo="$dir/.oxiguitar-todo.$$"
    awk -F'|' -v d="$set_dir" -v okfile="$sums.ok" -v pending="$pending" -v todo="$todo" '
        BEGIN { while ((getline l < okfile) > 0) ok[l] = 1 }
        (d "/" $6) in ok { next }
        $5 ~ /^archive:/ { print substr($5, 9) "|" $3 "|" $6 >> pending; next }
        { print > todo }' "$list_file"
    rm -f "$sums" "$sums.ok" "$list_file"
    [ -f "$todo" ] || : > "$todo"
    todo_files="$(wc -l < "$todo" | tr -d ' ')"
    if [ "$todo_files" -gt 0 ]; then
        download_files "$todo" "$set_dir" "$total_files" "$((total_files - todo_files))"
    fi
    rm -f "$todo"
    # A set that is one archive: fetched once, and only the files listed for
    # it are taken out of it, each checked on its own.
    if [ -s "$pending" ]; then
        read -r _ _ asum _ aurl < <(awk -F'|' -v id="$id" '$1 == "archive" && $2 == id' "$sets_file" | tr '|' ' ') || true
        [ -n "${aurl:-}" ] || { rm -f "$pending"; die "$id: sets.txt has no archive for it"; }
        arc="$dir/.oxiguitar-archive.$$"
        unpack="$dir/.oxiguitar-unpack.$$"
        printf '\r  downloading the archive'
        fetch "$aurl" "$arc" || { rm -rf "$arc" "$pending"; die "could not download $aurl"; }
        if [ "$(sha256 "$arc")" != "$asum" ]; then
            rm -rf "$arc" "$pending"
            die "the archive for $id does not match the checksum in sets.txt; it was thrown away."
        fi
        rm -rf "$unpack"; mkdir -p "$unpack"
        tar -xf "$arc" -C "$unpack" || { rm -rf "$arc" "$unpack" "$pending"; die "could not unpack the archive for $id (tar needs xz support)"; }
        # shellcheck disable=SC2094
        while IFS='|' read -r inner sum rel; do
            [ -f "$unpack/$inner" ] || { rm -rf "$arc" "$unpack" "$pending"; die "$inner is missing from the archive"; }
            if [ "$(sha256 "$unpack/$inner")" != "$sum" ]; then
                rm -rf "$arc" "$unpack" "$pending"
                die "$rel does not match the checksum in sets.txt; it was thrown away."
            fi
            mkdir -p "$(dirname "$set_dir/$rel")"
            mv "$unpack/$inner" "$set_dir/$rel"
        done < "$pending"
        rm -rf "$arc" "$unpack"
    fi
    rm -f "$pending"
    echo
    # Files an older version of the set left behind (the drum kit changed
    # from one to another and both showed in the list) are not part of it.
    if [ "$owned" = 1 ]; then
        expected="$dir/.oxiguitar-expected.$$"
        awk -F'|' -v id="$id" '$1 == "file" && $2 == id { print $6 }' "$sets_file" | LC_ALL=C sort > "$expected"
        (cd "$set_dir" && find . -type f | sed 's|^\./||' | LC_ALL=C sort) > "$expected.found"
        LC_ALL=C comm -13 "$expected" "$expected.found" | while IFS= read -r rel; do
            [ "$rel" = oxiguitar-set.json ] && continue
            rm -f -- "$set_dir/$rel"
            echo "  removed $rel (not part of this version of the set)"
        done
        rm -f "$expected" "$expected.found"
        find "$set_dir" -depth -type d -empty -exec rmdir {} \; 2>/dev/null || true
    fi
    role="$(field "$id" 4)"
    {
        printf '{\n  "name": "%s",\n  "role": "%s",\n  "order": %s,\n  "licence": "%s",\n  "credit": "%s",\n  "source": "%s"' \
            "$(json_escape "$(field "$id" 3)")" "$role" "$(order "$id")" "$(json_escape "$(field "$id" 5)")" \
            "$(json_escape "$(field "$id" 6)")" "$(json_escape "$(field "$id" 7)")"
        # With the other patches here, the file names each instrument, so the
        # MIDI plugin lists them by name and plays the recommended one.
        if [ "$withall" = 1 ]; then
            printf ',\n  "recommended": "%s",\n  "patches": {' "$(awk -F'|' -v id="$id" '$1 == "patch" && $2 == id && $5 == 1 { print $3 }' "$sets_file")"
            awk -F'|' -v id="$id" '$1 == "patch" && $2 == id { printf "%s\n    \"%s\": \"%s\"", (n++ ? "," : ""), $3, $4 }' "$sets_file"
            printf '\n  }'
        fi
        printf '\n}\n'
    } > "$set_dir/oxiguitar-set.json"
    # Everyone who plays must be able to read the set: curl makes the folders
    # it creates readable by its user alone (mode 750), and an installer run
    # by root with a strict umask makes files the same way.
    chmod -R a+rX "$set_dir"
done

# CREDITS.txt lists every set installed here, whatever its licence.
credits="$dir/CREDITS.txt"
{
    echo "OxiGuitar sound sets installed here"
    echo
    for id in $(all_ids); do
        [ -f "$dir/$id/oxiguitar-set.json" ] || continue
        echo "$id"
        echo "  by:      $(field "$id" 6)"
        echo "  licence: $(field "$id" 5)"
        echo "  source:  $(field "$id" 7)"
        notice="$(field "$id" 10)"
        [ -z "$notice" ] || echo "  credit:  $notice"
        echo
    done
} > "$credits"

# The same sets in the Flatpak's folder: a fresh copy of each set installed
# above, hard links where the folders share a disk. A folder there that this
# installer did not make is left alone.
if [ -n "$also" ]; then
    mkdir -p "$also"
    for id in $chosen; do
        [ -f "$dir/$id/oxiguitar-set.json" ] || continue
        if [ -e "$also/$id" ] && [ ! -f "$also/$id/oxiguitar-set.json" ]; then
            echo "$also/$id is not this installer's: left as it is"
            continue
        fi
        rm -rf "${also:?}/$id"
        cp -Rl "$dir/$id" "$also/$id" 2>/dev/null || { rm -rf "${also:?}/$id"; cp -R "$dir/$id" "$also/$id"; }
        chmod -R a+rX "$also/$id"
    done
    cp "$credits" "$also/CREDITS.txt"
    echo
    echo "OxiGuitar's Flatpak has them too, in $also"
fi

echo
echo "Done. OxiGuitar plays each kind of track with its set from the next time it plays; Tools, Plugins, MIDI (SoundFont, SFZ), Settings changes them."
echo "Credits are in $credits"
