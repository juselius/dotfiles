#!/usr/bin/env bash

top="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)/.."

cd $top

hm=$(nix eval -f ./npins home-manager.outPath |sed 's/"//g')
nixpkgs=$(nix eval -f ./npins nixpkgs.outPath |sed 's/"//g')

export NIX_PATH="home-manager=$hm nixpkgs=$nixpkgs"
nix-shell '<home-manager>' -A install

mkdir -p ~/.config/omf
[ -e ~/.config/nixpkgs/home.nix ] && rm ~/.config/nixpkgs/home.nix
[ -e ~/.config/fish/config.fish ] && rm ~/.config/fish/config.fish

~/.nix-profile/bin/home-manager switch -f $top
