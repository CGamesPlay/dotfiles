#!/usr/bin/env fish
# This script generates 06-eget.sh from the latest on github.

cd (dirname (status -f))/..
set target tasks/06-eget.sh

echo "#!/bin/bash
# This script is generated using "(status -f)"

if [ -x ~/.local/bin/eget ]; then exit 0; fi">$target
# Make the latest-tag lookup and the download fail loudly and quickly, instead
# of continuing with the request URL as the tag or an error page as the archive.
curl -fsSL https://zyedidia.github.io/eget.sh | tail +2 \
    | sed -e '/finalUrl=\$(curl /{s|\$(curl |\$(curl -f --retry 3 --max-time 30 |;s|$| \|\| return|;}' \
        -e 's|^curl -L "https://github.com/zyedidia/eget/releases/download/|curl -fL --retry 3 --max-time 120 "https://github.com/zyedidia/eget/releases/download/|' \
    >>$target
echo "
mkdir -p ~/.local/bin
mv eget ~/.local/bin/
" >>$target
chmod +x $target

if not grep -q -- 'finalUrl=$(curl -f --retry 3 --max-time 30 .* || return$' $target
    or not grep -q -- '^curl -fL --retry 3 --max-time 120 ' $target
    echo "$target: failed to patch upstream eget.sh" >&2
    exit 1
end
echo "$target updated"
