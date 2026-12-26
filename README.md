# My MacBook Dot Files Automation Management Repository


## 🗿 Overview

This [dotfiles](https://github.com/itkoren/dotfiles) repository is managed with [`chezmoi🏠`](https://www.chezmoi.io/), a great dotfiles manager.
The setup scripts are aimed for [MacOS](https://www.apple.com/jp/macos), [Ubuntu Desktop](https://ubuntu.com/desktop), and [Ubuntu Server](https://ubuntu.com/server). The first two (MacOS/Ubuntu Desktop) include settings for `client` machines and the latter one (Ubuntu Server) for `server` machines. 

The actual dotfiles exist under the [`home`](https://github.com/itkoren/dotfiles/tree/master/home) directory specified in the [`.chezmoiroot`](https://github.com/itkoren/dotfiles/blob/master/.chezmoiroot).
See [.chezmoiroot - chezmoi](https://www.chezmoi.io/reference/special-files-and-directories/chezmoiroot/) more detail on the setting.

## 📥 Setup

To set up the dotfiles run the appropriate snippet in the terminal.

### 💻 `MacOS`

- Configuration snippet of the Apple Silicon MacOS environment for client macnine:

```console
bash -c "$(curl -fsLS https://raw.githubusercontent.com/itkoren/dotfiles/main/setup.sh)"
```

### 🖥️ `Ubuntu`
- Configuration snippet of the Ubuntu environment for both client and server machine:

```console
bash -c "$(wget -qO - https://raw.githubusercontent.com/itkoren/dotfiles/main/setup.sh)"
```

### Minimal setup

The following is a minimal setup command to install chezmoi and my dotfiles from the github repository on a new empty machine:

> sh -c "$(curl -fsLS get.chezmoi.io)" -- init itkoren --apply

## ⚙️ Install & Setup Application Individually

This repository provides for the installation and setup of each application individually.
The desired application can be installed as follows (e.g., docker installation on MacOS):

```shell
bash install/macos/common/docker.sh
```

Each installation script can be found under the [`./install`](https://raw.githubusercontent/itkoren/dotfiles/main/install) directory.

## 🤖 Choosing Steps & Unattended Runs

`chezmoi init` asks once which setup steps this machine should run and stores the answers under `[data.steps]` in `~/.config/chezmoi/chezmoi.toml`. `chezmoi apply` does not ask again.
To change an answer, edit that section and run `chezmoi apply`. A step that is turned off is not marked as done, so it runs when you turn it on later.

To apply only the ordinary config files, with no scripts and without unlocking 1Password:

```shell
"$(chezmoi source-path)/../apply-unattended.sh"
```

It never asks a question, so it can run on a schedule. A file that was changed or deleted on this machine is left as it is, the rest is applied, and the skipped files are listed. The exit code is 0 when everything was applied, 3 when files were skipped and 1 for a real failure. It needs chezmoi 2.71 or later.

To preview the same run, use `DOTFILES_UNATTENDED=1 chezmoi diff`. Don't schedule `DOTFILES_UNATTENDED=1 chezmoi apply` itself, because it stops with an error at the first file that was changed on the machine.

This skips every script and `~/.config/age/key.txt`. Run a normal `chezmoi apply` at the machine for those.

## 🛠️ Update & Test 🧪

Updating and testing the dotfiles follows [chezmoi's daily operations](https://www.chezmoi.io/user-guide/daily-operations/).
To verify that the updated scripts work correctly, run the scripts on the actual local machine and on the docker container.

### 💡 Develop the Setup Scripts

The setup scripts are stored as shellscripts in an appropriate location under the [`./install`](https://raw.githubusercontent/itkoren/dotfiles/main/install) directory.
After verifying that the shellscript works, store the [chezmoi template](https://www.chezmoi.io/user-guide/templating/)-based file, which is based on the shellscript, in an appropriate location under the [`./home/.chezmoiscripts`](https://raw.githubusercontent/itkoren/dotfiles/main/home/.chezmoiscripts) directory.

Below is the correspondence between shellscript and template for docker installation on MacOS.
- The shellscript for docker: [`install/macos/common/docker.sh`](https://raw.githubusercontent/itkoren/dotfiles/main/install/macos/common/docker.sh)
- The chezmoi template for docker: [`home/.chezmoiscripts/macos/run_once_10-install-docker.sh.tmpl`](https://raw.githubusercontent/itkoren/dotfiles/main/home/.chezmoiscripts/macos/run_once_10-install-docker.sh.tmpl)

### 💾 Test on the Local Machine

Currently, chezmoi does not automatically reflect updated configuration files (ref. [twpayne/chezmoi#2738](https://github.com/twpayne/chezmoi/discussions/2738)).
The following command will execute the [`chezmoi apply`](https://www.chezmoi.io/reference/commands/apply/) command as soon as the file is modified using [`watchexec`](https://github.com/watchexec/watchexec).

```shell
make watch
```

The chezmoi documentation mentions automatica application by [`watchman`](https://facebook.github.io/watchman/). 
See [https://www.chezmoi.io/user-guide/advanced/use-chezmoi-with-watchman/](https://www.chezmoi.io/user-guide/advanced/use-chezmoi-with-watchman/) for more detail.

### 🐳 Test on Docker Container

Test the executation of the setup scripts on Ubuntu in its initial state.
The following command will launch the test environment using Docker 🐳.

```shell
make docker

# docker run -it -v "$(pwd):/home/$(whoami)/.local/share/chezmoi" dotfiles /bin/bash --login
# itkoren@5f93d270cb51:~$ 
```

Run the [`chezmoi init --apply`](https://www.chezmoi.io/user-guide/setup/#use-a-hosted-repo-to-manage-your-dotfiles-across-multiple-machines) command to verify that the system is set up correctly.

```shell
itkoren@5f93d270cb51:~$ chezmoi init --apply
```

### 🦇 Unit Test with [Bats](https://github.com/bats-core/bats-core) [![Unit test](https://raw.githubusercontent/itkoren/dotfiles/main/actions/workflows/test.yaml/badge.svg)](https://raw.githubusercontent/itkoren/dotfiles/main/actions/workflows/test.yaml)

Test the shellscript for setup with [Bash Automated Testing System (bats)](https://github.com/bats-core/bats-core).
The scripts for the unit test can be found under [`./tests`](https://raw.githubusercontent/itkoren/dotfiles/main/tests/install) directory.

## 👏 Acknowledgements

Inspiration and code was taken from many sources, including:

- [twpayne/chezmoi](https://github.com/twpayne/chezmoi) from [twpayne](https://github.com/twpayne).
- [alrra/dotfiles](https://github.com/alrra/dotfiles): macOS / Ubuntu dotfiles from [@alrra](https://github.com/alrra).
- [b4b4r07/dotfiles](https://github.com/b4b4r07/dotfiles): A repository that gathered files starting with dot from [@b4b4r07](https://github.com/b4b4r07).
- [da-edra/dotfiles](https://github.com/da-edra/dotfiles): Arch Linux config from [@da-edra](https://github.com/da-edra).

## 📝 License

The code is available under the [MIT license](https://raw.githubusercontent/itkoren/dotfiles/main/LICENSE).

## Last manual steps
- Set default spotlight search to cmd+shit+space and Raycast to cmd+space
- Configure right click
