#!/usr/bin/env bats

@test "vimcat retains complete UTF-8 characters at the ends of lines" {
    local input="$BATS_TEST_TMPDIR/input.txt"
    local rendered="$BATS_TEST_TMPDIR/rendered.txt"
    local plain="$BATS_TEST_TMPDIR/plain.txt"
    printf 'ASCII\nää\n€€\n°°\n猫\né\n\n' > "$input"

    run env VIMCAT_TEST_INPUT="$input" VIMCAT_TEST_OUTPUT="$rendered" vim -N -u NONE -i NONE -n -es \
        '+set encoding=utf-8 runtimepath^=.' \
        '+execute "edit " . fnameescape($VIMCAT_TEST_INPUT)' \
        '+call vimcat#Init({"rc": "NONE"})' \
        '+call vimcat#Run($VIMCAT_TEST_OUTPUT, 0, "", expand("%"))'
    [ "$status" -eq 0 ]

    local escape=$'\033'
    LC_ALL=C sed "s/${escape}[[][0-9;]*[A-Za-z]//g" "$rendered" | LC_ALL=C tr -d '\r' > "$plain"
    cmp "$input" "$plain"
}
