#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="${LARP_LITE_DIR:-$HOME/larp-lite/isolation}"
GAME="${LARP_GAME:-}"
PROTONPATH="${PROTONPATH:-$HOME/.steam/debian-installation/compatibilitytools.d/GE-Proton11-17-x86_64}"
SOFT_RT="${SOFT_RT:-1}"

if [[ -z "$GAME" ]]; then
  echo "Falta LARP_GAME (ruta a game_scarlett_master.exe)." >&2
  exit 1
fi
test_root="${BASE_DIR}/test"
cache="${BASE_DIR}/cache/larp"
if [[ ! -d "${cache}/shaders" ]] || [[ $(du -sb -- "${cache}/shaders" | cut -f1) -lt 1000000 ]]; then
  echo "Caché de shaders ausente o incompleta: ${cache}" >&2
  exit 42
fi

export HOME="${BASE_DIR}/home"
export XDG_CACHE_HOME="${BASE_DIR}/cache"
export XDG_DATA_HOME="${BASE_DIR}/data"
export LARP_HOME="${BASE_DIR}/home/larp"
export LARP_LINUX_CACHE="${BASE_DIR}/cache/larp"
export LARP_LINUX_DATA="${BASE_DIR}/data/larp"
export LARP_LINUX_LOG="${BASE_DIR}/logs/play.log"
export LARP_LINUX_CONFIG="${BASE_DIR}/linux.env"
export PROTONPATH

if [[ "$SOFT_RT" == "1" ]]; then
  export LARP_SOFT_RT=1
  export VKD3D_CONFIG="nodxr,pipeline_library_app_cache"
  empty_replace="${BASE_DIR}/empty-shader-replace"
  mkdir -p "${empty_replace}"
  export LARP_SHADER_REPLACE="${empty_replace}"
else
  export VKD3D_CONFIG="nodxr,pipeline_library_app_cache"
fi

exec "${test_root}/linux/run.sh" --gpu nvidia "$GAME" --console series-s --card-budget 6000 --stream-budget 3000 "$@"
