# Generate init commands for blobs installed under a private variant path.
# Executables are skipped: sepolicy forbids mounting over exec_type files, so
# devices/<variant>/init.<variant>.rc overrides those services instead.
BEGIN { FS = "[:;|]"; print "on early-init" }
/^[-]?vendor\// && index($2, "/bouquet/" variant "/") && $1 !~ /^-?vendor\/bin\// {
    sub(/^-/, "", $1)
    if (seen[$1]++ || $2 !~ /^vendor\//) exit 1
    print "    mount none /" $2 " /" $1 " bind"
    count++
}
END { if (!count) exit 1 }
