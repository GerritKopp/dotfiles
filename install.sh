#! /usr/bin/env zsh

# exit on error
set -e

#
# Copy dotfiles to your home directory
#

SRC_DIR=${0:A:h}

if [[ -z "${1:-}" ]]; then
  TARGET_DIR=${HOME}
  echo "Copies dotfiles to your home directory (${TARGET_DIR})."
else
  TARGET_DIR=${1}
  [[ "${TARGET_DIR}" != "/" ]] && TARGET_DIR=${TARGET_DIR%/}
  echo "Copies dotfiles to directory (${TARGET_DIR})."
fi

read -sk 1 "REPLY?Old files will be overwritten. Continue? (y/n) "
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  # create target dir
  if [[ ! -d "${TARGET_DIR}" ]]; then
    mkdir -p "${TARGET_DIR}"
  fi
  # copy all files
  cp -f "${SRC_DIR}/home/zprofile" "${TARGET_DIR}/.zprofile"
  cp -f "${SRC_DIR}/home/zsh_additions" "${TARGET_DIR}/.zsh_additions"
  cp -f "${SRC_DIR}/home/nanorc" "${TARGET_DIR}/.nanorc"
  cp -f "${SRC_DIR}/home/vimrc" "${TARGET_DIR}/.vimrc"
  mkdir -p "${TARGET_DIR}/.vim/colors"
  cp -f "${SRC_DIR}/vim/colors/catppuccin/catppuccin_mocha.vim" "${TARGET_DIR}/.vim/colors/catppuccin_mocha.vim"
  cp -f "${SRC_DIR}/vim/colors/molokai/molokai.vim" "${TARGET_DIR}/.vim/colors/molokai.vim"
  cp -f "${SRC_DIR}/vim/colors/snazzy/snazzy.vim" "${TARGET_DIR}/.vim/colors/snazzy.vim"
  mkdir -p "${TARGET_DIR}/.config/ghostty/auto"
  cp -f "${SRC_DIR}/home/config/starship.toml" "${TARGET_DIR}/.config/starship.toml"
  cp -f "${SRC_DIR}/home/config/ghostty/config" "${TARGET_DIR}/.config/ghostty/config"
  if [[ ! -f "${TARGET_DIR}/.config/ghostty/auto/theme.ghostty" ]]; then
    cp "${SRC_DIR}/home/config/ghostty/auto/theme.ghostty" "${TARGET_DIR}/.config/ghostty/auto/theme.ghostty"
  fi

  # write include for shell additions to default shell config
  if [[ "${TARGET_DIR}" = "${HOME}" ]]; then
    INCLUDE_LINE='. ~/.zsh_additions'
  else
    INCLUDE_LINE=". \"${TARGET_DIR}/.zsh_additions\""
  fi
  if [[ -f "${TARGET_DIR}/.zshrc" ]] && grep -Fxq -- "${INCLUDE_LINE}" "${TARGET_DIR}/.zshrc"; then
      echo "Includes already present."
  else
      echo "Adding includes to ${TARGET_DIR}/.zshrc"
      if [[ -s "${TARGET_DIR}/.zshrc" ]] && [[ -n "$(tail -c 1 "${TARGET_DIR}/.zshrc")" ]]; then
        printf '\n' >> "${TARGET_DIR}/.zshrc"
      fi
      printf '%s\n' "${INCLUDE_LINE}" >> "${TARGET_DIR}/.zshrc"
  fi

  # Set git config
  if type git &>/dev/null; then
    read -sk 1 "REPLY?Configure Git name and email? (y/n) "
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
      echo "Git configuration (global)"
      read -r "GIT_USERNAME?Enter your name: "
      if [[ -n "${GIT_USERNAME}" ]]; then
        echo "Your global Git username will be \"${GIT_USERNAME}\"."
        git config --global user.name "${GIT_USERNAME}"
      else
        echo "Empty name provided, skipping Git username."
      fi
      read -r "GIT_EMAIL?Enter your email address: "
      if [[ -n "${GIT_EMAIL}" ]]; then
        echo "Your global Git email address will be \"${GIT_EMAIL}\"."
        git config --global user.email "${GIT_EMAIL}"
      else
        echo "Empty email provided, skipping Git email."
      fi
    else
      echo "Skipping Git configuration."
    fi
  else
    echo "Git is currently not installed. Remember to setup your name after installation."
  fi

  # install finished
  echo "Done."
else
  # install canceled
  echo "Canceled."
fi
