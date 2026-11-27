#!/usr/bin/env fish

set -l repo minhmc2007/fuck-slop
if set -q FUCK_SLOP_REPO
    set repo $FUCK_SLOP_REPO
end

set -l branch main
if set -q FUCK_SLOP_BRANCH
    set branch $FUCK_SLOP_BRANCH
end

set -l raw https://raw.githubusercontent.com/$repo/$branch
if set -q FUCK_SLOP_RAW_BASE
    set raw $FUCK_SLOP_RAW_BASE
end

set -l dir (dirname (status filename))
set -l local $dir/install.sh

if test -f $local
    bash $local $argv
    exit $status
end

set -l url $raw/install.sh
set -l tmp (mktemp)

wget -q --timeout=20 --tries=3 -O $tmp $url
or begin
    echo "error: download failed: $url" >&2
    rm -f $tmp
    exit 1
end

bash $tmp $argv
set -l code $status
rm -f $tmp
exit $code
