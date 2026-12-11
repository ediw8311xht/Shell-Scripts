#!/usr/bin/env bash

_main_make_run_cpp() {
  local OUT_DIR="${XDG_CACHE_HOME:-"${HOME}/.cache"}/cpp_bin_out"
  if [[ ! -d "${OUT_DIR}" ]] ; then echo "couldn't find outdir"; return 10; fi
  local OUT_FILE="${OUT_DIR}/$(date +'%y_%m_%d__%H_%M_%S').out"
  local MOST_RECENT_OUT="${OUT_DIR}/out"
  local EXIT_CODE
  local RUN_FILE=""
  local INFO_FILE="./.my_info"
  local CPP_COMMAND='g++'
  local VALGRIND=false
  local ARGS=(
    -std="c++23"
  )
  declare -a INCLUDE_FILES

  # Functions
  _run_valgrind() {
    valgrind "${1}"
  }
  _check_files() {
    if [[ "${#}" -le 0 ]]; then
      return 0
    elif [[ ! -f "${1}" ]]; then
      printf "File Not Found: '%s'\n" "${1}" >&2
      exit 1
    else
      _check_files "${@:2}"
    fi
  }
  _handle_args() {
    while [[ "${#}" -gt 0 ]]; do
      if [[ "${1,,}" =~ ^(-v|--valgrind)$ ]] ; then
        VALGRIND=true
      elif [[ "${1,,}" =~ ^(-w|-wall|--wall)$ ]] ; then
        ARGS+=('-Wall')
      elif [[ "${1##*.}" =~ [.].*info$ ]]; then
        INFO_FILE="${1}"
      elif [[ "${1,,}" =~ ^-[a-z]$ ]]; then
        INCLUDE_FILES+=("${1}" "${2}")
        shift 1
      elif [[ -n "${1}" ]] && _check_files "${@}"; then
        RUN_FILE="${*}"
        return 0
      elif ! RUN_FILE="$(fd -e .cpp -e .h)"; then
        echo "No .cpp/.h files found" >&2
        return 1
      else
        return 0
      fi
      shift 1
    done
  }

  _handle_args "${@}"
  if [[ -f "${INFO_FILE}" ]]; then
    xargs "${CPP_COMMAND}" "${ARGS[@]}" @"${INFO_FILE}" -o "${OUT_FILE}" <<<"${RUN_FILE}"
  else
    xargs "${CPP_COMMAND}" "${ARGS[@]}" "${INCLUDE_FILES[@]}" -o "${OUT_FILE}" <<<"${RUN_FILE}"
  fi


  EXIT_CODE="$?"

  if [[ "${EXIT_CODE}" -eq 0 ]] && [[ -f "${OUT_FILE}" ]]; then
    # run binary
    if [[ -f "${MOST_RECENT_OUT}" ]] ; then rm "${MOST_RECENT_OUT}" ; fi
    cp "${OUT_FILE}" "${MOST_RECENT_OUT}"
    "${OUT_FILE}"
    # run valgrind
    if $VALGRIND ; then _run_valgrind --leak-check=yes -v "${OUT_FILE}"; fi
  fi
}

_main_make_run_cpp "${@}"
