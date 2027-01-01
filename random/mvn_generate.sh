#!/usr/bin/env bash

_generate_mvn_project() {
  local MVN_TYPE="${MVN_TYPE:-mvn}"
  local JAVA_VERSION="${JAVA_VERSION:-17}"
  local ARGS=()
  local MVN_DIR="${MVN_DIR:-"${CODING}/JAVA/Maven"}"

  _update_versions() {
    ${MVN_TYPE} versions:use-latest-releases
  }
  _setup() {
    export JAVA_HOME="/usr/lib/jvm/java-${JAVA_VERSION}-openjdk/"

    local ARTIFACT_ID="${1}"
    local GROUP_ID="${2:-"com.maxballard.java"}"

    # if [[ ! -d "${MVN_DIR}" ]] || ! cd "${MVN_DIR}"; then
    #   echo "Couldn't cd into directory: '${MVN_DIR}'" >&2
    #   return 1
    # fi
    local settings=(
      archetypeGroupId=com.maxballard.java
      archetypeArtifactId=maximilian-template-archetype
      archetypeVersion=1.0-SNAPSHOT
      artifactId="${ARTIFACT_ID}"
      groupId="${GROUP_ID}"
      javaVersion="${JAVA_VERSION}"
      version=1.0.0
      interactiveMode=false
    )
    ${MVN_TYPE} archetype:generate "${settings[@]/#/-D}"
  }

  _spring() {
    # maybe i will add this later idk
    # local PID_FILE="${PWD}/.java_pid"
    # case "${1,,}" in
    # stop)
    #   killall <<< <(
    #   return
    #   ;;
    # restart) killall ;;
    # run) ;;
    # *) ;;
    # esac
    case "${1,,:-"n"}" in
    v) ${MVN_TYPE} "${ARGS[@]}" versions:use-latest-releases ;;
    *) ${MVN_TYPE} "${ARGS[@]}" spring-boot:run "${@}" ;;
    esac
  }

  _handle_args() {
    while [[ "${#}" -gt 0 ]]; do
      case "${1,,}" in
      h | help)
        declare -f "${FUNCNAME[0]}" |
          sed -E -e '/^\s+case\s+/,/[; ]esac[; ]/!d' |
          shellharden --syntax ''
        return
        ;;
      m  | mvnw)    MVN_TYPE='./mvnw' ;;
      c  | clean)   ARGS+=(clean) ;;
      i  | install) ${MVN_TYPE} "${ARGS[@]}" clean install ;;
      x  | exec)    ${MVN_TYPE} "${ARGS[@]}" compile exec:java ;;
      xx | execx)   ${MVN_TYPE} "${ARGS[@]}" compile exec:exec ;;
      de | deps)    ${MVN_TYPE} "${ARGS[@]}" dependency:sources ;;
      co | compile) ${MVN_TYPE} "${ARGS[@]}" compile ;;
      sp | spring)
        MVN_TYPE="./mvnw"
        _spring "${@:2}"
        return
        ;;
      se | setup)
        _setup "${@:2}"
        return
        ;;
      *)
        echo -e "${COLOR_ERROR}Command: '${1,,}' not found" >&2
        return 1
        ;;
      esac
      shift 1
    done
  }

  _handle_args "${@}"
}
#
_generate_mvn_project "${@}"
# ./n.sh
# ./mvnw spring-boot:run
