#!/usr/bin/env bash

_my_dmenu() {
  # local DM_SETTINGS=()
  # read -r -d '' DM_SETTINGS < <(tr '\n' ' ' <<EOF
  # mapfile -d $'\n ' DM_SETTINGS < <(tr '\n' ' ' <<EOF
  local DM_SETTINGS="${XDG_CONFIG_HOME}/dmenu/dmenurc" # exports DMENU_OPTIONS and DMENU_OPTIONS_G
  # shellcheck source=/dev/null
  source "${DM_SETTINGS}"
  # provides DMENU_OPTIONS && DMENU_OPTIONS_G
  local DMENU_COMMAND='bemenu'
  local PROMPT=">"
  local RUN_WITH_SELECTION
  local LEFT_OVER_ARGS=()
  _j4_run() {
    # export BEMUNU_OPTS="-W 0.4 --tf '#f8f8f2' --tb '#6272a4' --fb '#282a36' --ff '#f8f8f2' --nb '#00000099' --nf '#AAAAAA' --hb '#44475a' --hf '#50fa7b' --sb '#44AA44' --sf '#000000' --scb '#282a36' --scf '#ff79c6' --fn 'Hack:style=Regular:pixelsize=12:antialias=true:autohint=true'"
    j4-dmenu-desktop --i3-ipc --dmenu="bemenu -p '${PROMPT}'"
    # bemenu #--dmenu="dmenu -p '${PROMPT}' ${DMENU_OPTIONS_G}"
  }
  _dm_run() {
    # shellcheck disable=SC2086
    timeout --kill-after=50 50 "${DMENU_COMMAND}" -p "${PROMPT}" \
      < <(sed -e "s|$HOME|~|" /dev/stdin) |
      sed "s|\~|$HOME|"
  }
  _dm_input() {
    # shellcheck disable=SC2086
    if [[ "${1,,}" = "null" ]]; then
      bemenu -p "${PROMPT}" </dev/null
    else bemenu -p "${PROMPT}"; fi
  }
  _handle_args() {
    while [[ "${#}" -gt 0 ]]; do
      case "${1,,}" in
      -run) DMENU_COMMAND="j4" ;;
      -run-def) DMENU_COMMAND="bemenu-run" ;;
      --run-with-command) RUN_WITH_SELECTION="${2}" && shift 1 ;;
      --run-with-xargs) RUN_WITH_SELECTION="xargs ${2}" && shift 1 ;;
      -input-null) DMENU_COMMAND="input-null" ;;
      -input) DMENU_COMMAND="input" ;;
      -p | -prompt) PROMPT="${2}" && shift 1 ;;
      -h | --help) declare -f "${FUNCNAME[0]}" && exit 0 ;;
      *) LEFT_OVER_ARGS+=("${1}") ;;
      esac
      shift 1
    done
  }
  #shellcheck disable=SC2046,SC2086# {{{
  # --kill after
  # [[ -n "${RUN_WITH_SELECTION}" && "${DMENU_COMMAND}" != "dmenu" ]] && echo "Run with selection ignored for non"}}}
  _handle_args "${@}"
  case "${DMENU_COMMAND}" in
  input) _dm_input ;;
  input-null) _dm_input null ;;
  j4) _j4_run "${LEFT_OVER_ARGS[@]}" ;;
  *) _dm_run "${@}" | ${RUN_WITH_SELECTION:-xargs -0 echo} ;;
  esac
}

_my_dmenu "${@}"
