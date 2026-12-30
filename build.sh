#!/usr/bin/bash

EXEDIR="$(dirname "$0")"

patch=false
while getopts "p" opt; do
  case "$opt" in
    p) patch=true ;;
    *) echo "Usage: $0 [-p]" >&2; exit 1 ;;
  esac
done
shift "$((OPTIND - 1))"

podman image exists torsocks-simple || podman build -t torsocks-simple "$EXEDIR" && {
  [[ $patch == true ]] && sh "$EXEDIR/rm-dead-bridges.sh"
  podman compose build
  podman compose up -d
}
