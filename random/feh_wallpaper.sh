#!/usr/bin/env bash

_feh_wallpaper() {

  command -v dunst &&
    local DUNST_INSTALLED=true ||
    local DUNST_INSTALLED=false
  local DATA_FILE="$HOME/bin/Data/xwallautoDATA.txt"
  local DATA_LINES=5
  local IS_DM=false
  local L_DIRS=()
  local L_PICS=()
  local MY_DMENU="${DMENU_SCRIPT:-dmenu}"
  local SILENT=false
  local UPDATE=false
  local MAIN_DIR
  local DPOS
  local PICPOS
  local PARGS
  local PICTURE
  local FD_SEARCH_ARGS=(
    '--absolute-path' # search by absolute path
    '--follow' # follow symbolic links
    '--exact-depth' '1'
    '-e '{jpg,jpeg,png,webp}
    '--format' '{}' '.'
  )

  _my_printer() {
    printf "%3d\t%s" "${@}"
  }

  _feh_set() {
    #-----UPDATE-DATA-FILE---------------------------------------------------------#
    _update_data_file
    feh "${PARGS[@]:---bg-fill}" "${1:-"${PICTURE}"}"
  }

  _notify_wallpaper_change() {
    local string
    # -- Uncomment this if you want to close already open notification --
    # "${DUNST_INSTALLED}" && dunstctl close-all
    echo "${L_PICS[${PICPOS}]##*/}"
    string=(
      "feh ${PARGS[*]:---bg-fill}"
      "$(_my_printer "${DPOS}"  "$(basename "${L_DIRS[${DPOS}]}")")"
      "$(_my_printer "${PICPOS}"  "$(basename "${PICTURE}")")"
    )

    if "${DUNST_INSTALLED}" ; then
      dunstify --appname="Wallpaper Script" -- "${string[0]}" "$(printf '%s\n' "${string[@]:1}")"
    else
      notify-send --appname="Wallpaper Script" "${string[0]}" "$(printf '%s\n' "${string[@]: 1}")"
    fi
  }

  _init_data_file() {
    touch "${DATA_FILE}"
    local lines="$(wc -l <"${DATA_FILE}")"
    [[ "${lines}" -lt "${DATA_LINES}" ]] &&
      yes "" | head -n "$((DATA_LINES + 1))" >"${DATA_FILE}" # IF DATA FILE IS EMPTY THEN ADD LINES
  }

  #-------------RESERVE-FIRST-LINE--#
  _read_from_data_file() {
    MAIN_DIR="$(sed -n 2p "${DATA_FILE}")"
    DPOS="$(sed     -n 3p "${DATA_FILE}")"
    PICPOS="$(sed   -n 4p "${DATA_FILE}")"
    PARGS="$(sed    -n 5p "${DATA_FILE}")"
    PICTURE="$(sed  -n 6p "${DATA_FILE}")"
    [[ -d "${MAIN_DIR}" ]] || MAIN_DIR="$HOME/Pictures/Wallpapers"
    [[ "${DPOS}" =~ ^[1-9][0-9]*$ ]] || DPOS=0
    [[ "${PICPOS}" =~ ^[1-9][0-9]*$ ]] || PICPOS=0
  }

  _update_data_file() {
    sed -i '2s#.*#'"${MAIN_DIR}"'#' "${DATA_FILE}"
    sed -i '3s#.*#'"${DPOS}"'#'     "${DATA_FILE}"
    sed -i '4s#.*#'"${PICPOS}"'#'   "${DATA_FILE}"
    sed -i '5s#.*#'"${PARGS[*]}"'#' "${DATA_FILE}"
    sed -i '6s#.*#'"${PICTURE}"'#'  "${DATA_FILE}"
  }

  _pic_find() {
    # --follow - (follow symlinks)
    fd  -a -L \
        --exact-depth 1     \
        -e 'jpg' -e 'jpeg'  \
        -e 'webp' -e 'png'  \
        --format '{}'       \
        . "${1}"            \
        | sort -u
  }

  _dirs_with_pics() {
    fd  -L \
        --exact-depth 1   \
        --type directory  \
        --type symlink    \
        --absolute-path   \
      . "${MAIN_DIR}"     \
      | sort -u
  }

  _set_vars() {
  mapfile -t "L_DIRS" < <(_dirs_with_pics)
  [[ "$(( DPOS %= "${#L_DIRS[@]}" ))" -ge 0 ]] || (( DPOS += "${#L_DIRS[@]}" ))

  mapfile -t "L_PICS" < <(_pic_find "${L_DIRS[ "${DPOS}" ]}")
  [[ "$(( PICPOS %= "${#L_PICS[@]}" ))" -ge 0 ]] || (( PICPOS += "${#L_PICS[@]}" ))

      #------------------------------------------------------------------------------#
  }

  _dmenu_set() {
    PICTURE="$(fd -L -tf -e 'jpeg' -e 'webp' -e 'png' -e 'jpg' . "${MAIN_DIR}" | "${MY_DMENU}")"
  }

  _go_direction() {
    UPDATE=true
    case "${1,,}" in
      left)    PICPOS=0;  ((DPOS--)) ;;
      right)   PICPOS=0;  ((DPOS++)) ;;
      up)    ((PICPOS++)) ;;
      down)  ((PICPOS--)) ;;
    esac
  }

  _handle_args() {
    case "${1,,}" in
      dmenu)              _dmenu_set ;;
      left|right|up|down) _go_direction "${1,,}" ;;
      --silent)           SILENT=true ;;
      --pargs)            PARGS=("${2}"); shift 1 ;;
    esac
    shift 1
    [[ "$#" -ge 1 ]] && _handle_args "${@}"
  }

  main() {
    _init_data_file
    _read_from_data_file
    _handle_args "${@}"

    if "${UPDATE}" ; then
      _set_vars
      PICTURE="${L_PICS["${PICPOS}"]}"
      _feh_set
    else
      _feh_set
    fi

    #------------------------------------------------------------------------------#


    #-----NOTIFICATION-------------------------------------------------------------#
    "${SILENT}" || _notify_wallpaper_change
  }

  main "${@}"
}

_feh_wallpaper "${@}"
