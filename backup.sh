#!/bin/bash

BUNDLE_DIR="bundles"
CLONE_DIR="clones"
GITHUB_USER="theraphael0000"
mkdir -p "$BUNDLE_DIR"
mkdir -p "$CLONE_DIR"

echo "Fetching repositories from GitHub..."

while read -r line; do
    name=$(echo "$line" | jq -r '.name')
    ssh_url=$(echo "$line" | jq -r '.ssh_url')

    REPO_DIR="$CLONE_DIR/$name"
    REPO_BUNDLE="$BUNDLE_DIR/$name.bundle"

    echo "---- $name ----"
    echo "git clone"
    git clone --mirror --quiet "$ssh_url" $REPO_DIR
    echo "git fetch"
    git --git-dir=$REPO_DIR fetch --all --prune --quiet
    echo "git bundle"
    git --git-dir=$REPO_DIR bundle create --quiet $REPO_BUNDLE --all

done < <(curl -s https://api.github.com/users/$GITHUB_USER/repos?per_page=1000 | jq -c '.[]')


borg create /mnt/samba/backups/github_repositories::{now} bundles
