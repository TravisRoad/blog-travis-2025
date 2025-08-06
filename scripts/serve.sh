#!/usr/bin/env bash

DIR_NAME="$(dirname $0)"
{
  cd "${DIR_NAME}"/../build || exit 1
  python3 -m http.server 58080
}
