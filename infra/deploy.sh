#!/usr/bin/env bash
# Builds and deploys zootle (Lambda + CloudFront), then clears CloudFront's cache
# so the new page shows right away.
set -euo pipefail
cd "$(dirname "$0")"

# zootle lives in the personal AWS account; refuse to deploy anywhere else.
expected_account=337392631707
account=$(aws sts get-caller-identity --query Account --output text)
if [ "$account" != "$expected_account" ]; then
  echo "Refusing to deploy: these AWS credentials are for account $account, not zootle's ($expected_account)." >&2
  echo "Unset AWS_PROFILE (or use the default profile) and try again." >&2
  exit 1
fi

./build.sh
sam deploy --no-confirm-changeset --no-fail-on-empty-changeset

distribution_id=$(aws cloudformation describe-stacks --stack-name zootle --region us-east-1 \
  --query "Stacks[0].Outputs[?OutputKey=='DistributionId'].OutputValue" --output text)
aws cloudfront create-invalidation --distribution-id "$distribution_id" --paths '/*' \
  --query 'Invalidation.Id' --output text
