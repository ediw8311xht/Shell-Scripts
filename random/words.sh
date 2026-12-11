#!/usr/bin/env bash

__in_array() {
  if   [[ "${#}" -le 1     ]] ; then return 1
  elif [[ "${1}"  = "${2}" ]] ; then return 0
  else __in_array "${1}" "${@:3}" ; fi
}
__print_with_color() {
  echo -ne "\e[${1}m"
  printf "%s" "${@:2}"
}
__words_txt__main() {
  local FG_BLUE=$'0;34'
  local FG_YELLOW=$'2;33'
  local FG_GRAY=$'0;90'
  local NEWLINE=$'\n'
  # local =$'0;33'
  local WORDFILE="${HOME}/Personal/words.txt"
  local WORDLIST
  local arg_word
  local arg_definition
  local command=print
  __words_txt__word_exists() {
    [[ -n "${arg_word,,}" ]] || { echo "Word can't be empty"; exit 1; }
    __in_array "${arg_word,,}" "${WORDLIST[@]}"
  }
  __words_txt__print_table() {
    column \
      --separator '|'          \
      --table                  \
      --table-colorscheme=blue \
      --wrap-separator "|"     \
      -C "name=word,color=${FG_BLUE},headercolor=${FG_GRAY},wrap,wrapnl"       \
      -C "name=definition,color=${FG_YELLOW},headercolor=${FG_GRAY},wrap,wrapnl" \
      --table-truncate "definition" \
      "${WORDFILE}"
      # --output-separator $'\t'
  }
  __words_txt__print_local_definition() {
    sed --quiet -E "s/^(${arg_word,,})\|(.*[a-zA-Z]+[^\n]*)[\n]?$/\2/p" "${WORDFILE}"
  }
  __words_txt__print_external_definition() {
    if command -v sdcv > /dev/null ; then
      sdcv -n -e -0 "${arg_word}" | elinks -dump -dump-color-mode 1
    fi
  }
  __words_txt__print_word() {
    if __words_txt__word_exists ; then
      __print_with_color "${FG_BLUE}"   "${arg_word,,}: "
      __print_with_color "${FG_YELLOW}" \
        "$(__words_txt__print_local_definition)" \
        "${NEWLINE}"
    else
      echo -e "\e[31mWord, '${arg_word,,}', not found" >/dev/stderr; return 1
    fi
  }
  __words_txt__print() {
    if [[ -n "${arg_word}" ]] ; then
      __words_txt__print_word "${arg_word}"
    else
      __words_txt__print_table
    fi
  }
  __words_txt__add_word() {
    if __words_txt__word_exists ; then
      echo -e "\e[31mWord already exists in file." >/dev/stderr
      return 1
    else
      echo "${arg_word,,}|${arg_definition,,}" >> "${WORDFILE}"
      echo -e "\e[32mAdded '${arg_word,,}' to file.\e[0m"
      __words_txt__print_table
    fi
  }
  __words_txt__remove_word() {
    if __words_txt__word_exists ; then
      sed -E --in-place="$(date +'%s').bak" "/^${arg_word,,}(\||$)/d" "${WORDFILE}" \
        && echo -e "\e[32mWord removed"
      __words_txt__print_table
    else
      echo -e "\e[31mWord, '${arg_word,,}' not found" >/dev/stderr
      return 1
    fi
  }
  __words_txt__sort_file() {
    sort "${@:---dictionary-order}" "${WORDFILE}" -o "${WORDFILE}"
    __words_txt__print_table
  }
  __words_txt__overwrite_word() {
    __words_txt__remove_word &>/dev/null
    echo "${arg_word,,}|${arg_definition,,}" >> "${WORDFILE}"
    __words_txt__print_table
  }
  handle_args() {
    case "${1,,}" in
       -d|--delete|\
       -r|--remove)    command="remove"
    ;; -p|--print)     command="print"
    ;; -e|--external)  command="external"
    ;; -a|--add)       command="add" #default
    ;; -o|--overwrite) command="overwrite"
    ;; -s|--sort)      command="sort"
    ;; -*) echo -e "\e[31mUnknown flag: '${1,,}'"; exit 1
    ;;  *) arg_definition="${arg_word:+"${1}"}"
           arg_word="${arg_word:-"${1}"}"

    ;; esac
    [[ "${#}" -ge 2 ]] && handle_args "${@:2}"
  }

  # populating `$WORDLIST`
  mapfile -t WORDLIST < <(cut -d'|' -f1 "${WORDFILE}")
  # arguments
  handle_args "${@}"

  case "${command}" in
     remove)    __words_txt__remove_word
  ;; add)       __words_txt__add_word
  ;; overwrite) __words_txt__overwrite_word
  ;; print)     __words_txt__print
  ;; sort)      __words_txt__sort_file
  ;; external)  __words_txt__print_external_definition
  ;; *)         __words_txt__print
  ;; esac
}

__words_txt__main "${@}"
