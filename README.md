# Homebrew tap for Oberth

[Oberth](https://github.com/kganitis/oberth) is a local console for every project on your Mac: it starts and stops dev servers, shows what is running and what is waiting for you, and gives your coding agents the same view.

## Install

```bash
brew install kganitis/oberth/oberth
oberth setup
```

`oberth setup` asks which folder holds your projects, builds the menu bar app into `~/Applications`, registers Oberth's MCP server with Claude Code if you have it, and starts Oberth with `brew services`. The dashboard is then on <http://127.0.0.1:7777/>.

It needs macOS and the Xcode Command Line Tools (`xcode-select --install`) for the menu bar app. Homebrew installs Node.js.

## Update

```bash
brew upgrade oberth
oberth setup
```

The second step rebuilds the menu bar app for the new version.

## Uninstall

```bash
brew services stop oberth
bash "$(brew --prefix oberth)/libexec/scripts/uninstall.sh"
brew uninstall oberth
```

This keeps your settings and history in `~/Library/Application Support/oberth`. Delete that folder too to remove everything.

## When something doesn't work

`oberth doctor` checks the service, its Node, `config.json`, the menu bar app and the rest, with a fix for each problem. The service's log is `$(brew --prefix)/var/log/oberth.log`. `oberth report` opens a bug report on [Oberth's issues](https://github.com/kganitis/oberth/issues), filled in from doctor, for you to read and submit.

This tap follows Oberth's releases on its own: a daily job moves the formula to the newest one after installing and testing it.
