#!/bin/bash

# Usage example:
# run-devcontainer.sh my-image -- -v /foo:/bar -d /dev/ttyUSB0:/dev/ttyUSB0

if [[ $# -eq 0 || ( $# -gt 1 && $2 != -- ) ]]; then
  printf 'Usage: %s IMAGE [-- DOCKER_RUN_ARG ...]\n' "$0" >&2
  exit 2
fi

IMAGE=$1
shift
if [[ ${1:-} == -- ]]; then
  shift
fi
DOCKER_RUN_ARGS=("$@")

CONTAINER_HOME=$(
  docker run --rm --entrypoint sh "${IMAGE}" \
    -c 'getent passwd 1000 | cut -d: -f6'
)

docker run --rm -it \
    --user $(id -u):$(id -g) \
    -v ${SSH_AUTH_SOCK}:/ssh-agent \
    -e SSH_AUTH_SOCK=/ssh-agent \
    -e DEVCONTAINER_NAME=${IMAGE} \
    --network host \
    -v ${HOME}/.config/nvim:${CONTAINER_HOME}/.config/nvim:ro \
    -v "${HOME}/.gitconfig:${CONTAINER_HOME}/.gitconfig:ro" \
    -v "${HOME}/.zsh_history:${CONTAINER_HOME}/.zsh_history" \
    -v $(pwd):/workspace \
    -w /workspace \
    "${DOCKER_RUN_ARGS[@]}" \
    ${IMAGE} \
    zsh

# Another way to run:
#
#docker run --rm -it \
#    -e LOCAL_USER_ID=`id -u $USER` \
#    -v ${SSH_AUTH_SOCK}:/tmp/ssh-agent \
#    -v `pwd`:/workspace \
#    --ulimit nofile=262144:262144 \
#    ${IMAGE}
