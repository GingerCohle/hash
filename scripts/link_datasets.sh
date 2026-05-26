#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p data
ln -sfn ../../ActivityNet data/activitynet
ln -sfn ../../fcv data/fcv
ln -sfn ../../hmdb data/hmdb
ln -sfn ../../ucf data/ucf

echo "Dataset links:"
ls -l data
