#!/usr/bin/env bash
# Builds and deploys zootle (Lambda + CloudFront), then clears CloudFront's cache
# so the new page shows right away.
set -euo pipefail
cd "$(dirname "$0")"

./build.sh
sam deploy --no-confirm-changeset --no-fail-on-empty-changeset

distribution_id=$(aws cloudformation describe-stacks --stack-name zootle --region us-east-1 \
  --query "Stacks[0].Outputs[?OutputKey=='DistributionId'].OutputValue" --output text)
aws cloudfront create-invalidation --distribution-id "$distribution_id" --paths '/*' \
  --query 'Invalidation.Id' --output text
