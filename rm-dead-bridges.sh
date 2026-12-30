#!/usr/bin/bash

EXEDIR="$(dirname "$0")"

cd $EXEDIR
find . -maxdepth 1 -type f -name 'patch' -exec mv {} patch.bak \;
patch_tmp=$(mktemp)
podman compose logs --no-log-prefix 2>/dev/null | awk '{
  if ($7=="unable") {
    rsa_id=$17
    sub(/^RSA_ID=/,"",rsa_id)
    c[$15 FS rsa_id]++
  } else if ($5=="Tried") {
    c[$10 FS $24]++
  } else if ($6=="100%") {
    bsc++
  }
}
END {
  for (r in c)
    if (c[r] >= bsc+0)
      print r
}
' | sort - > patch
sort -mu patch* > $patch_tmp && mv $patch_tmp patch

patch_torrc() {
  torrc="$1"
  torrc_tmp=$(mktemp)
  cp $torrc "${torrc}.bak"
  grep -vFf patch $torrc | sort -R > $torrc_tmp &&
  (( $(wc -c < $torrc_tmp) != $(wc -c < "${torrc}.bak") )) &&
  mv $torrc_tmp $torrc
  wc -l "$torrc"* | head -n -1
}
export -f patch_torrc
find . -mindepth 2 -maxdepth 2 -type f -name 'torrc' -exec bash -c 'patch_torrc "$1"' _ {} \;

cd - >/dev/null
