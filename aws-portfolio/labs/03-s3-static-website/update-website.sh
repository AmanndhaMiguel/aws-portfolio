#!/bin/bash
set -euo pipefail
BUCKET="${1:?Uso: bash update-website.sh NOME_DO_BUCKET}"
SOURCE="${2:-$HOME/sysops-activity-files/static-website}"
aws s3 cp "$SOURCE/" "s3://$BUCKET/" --recursive --acl public-read
