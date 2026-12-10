#!/usr/bin/env bash
# Publish bayankhalighi.com to S3 and optionally invalidate CloudFront.
# Usage: AWS_PROFILE=personal ./deploy/publish.sh
#
# Requires: aws CLI with a [profile personal] that can write to s3://bayankhalighi.com
# and (if DISTRIBUTION_ID is set or discoverable) cloudfront:CreateInvalidation.
set -euo pipefail
cd "$(dirname "$0")/.."

BUCKET="bayankhalighi.com"
PROFILE="${AWS_PROFILE:-personal}"

# The site is a single self-contained page + favicon is inlined (data URI).
# Publish only canonical content — variants stay local/git-only.
aws --profile "$PROFILE" s3 cp index.html "s3://${BUCKET}/index.html" \
  --cache-control "public, max-age=300, must-revalidate" \
  --content-type "text/html; charset=utf-8"

# 404 → home so deep links don't dead-end
aws --profile "$PROFILE" s3 cp index.html "s3://${BUCKET}/404.html" \
  --cache-control "public, max-age=300, must-revalidate" \
  --content-type "text/html; charset=utf-8"

# CloudFront invalidation if a distribution exists for this domain
DIST_ID="${DISTRIBUTION_ID:-}"
if [ -z "$DIST_ID" ]; then
  DIST_ID=$(aws --profile "$PROFILE" cloudfront list-distributions \
    --query "DistributionList.Items[?contains(Aliases.Items || \`[]\`, 'bayankhalighi.com')].Id | [0]" \
    --output text 2>/dev/null || true)
  [ "$DIST_ID" = "None" ] && DIST_ID=""
fi
if [ -n "$DIST_ID" ]; then
  echo "Invalidating CloudFront distribution ${DIST_ID}..."
  aws --profile "$PROFILE" cloudfront create-invalidation \
    --distribution-id "$DIST_ID" --paths "/*" >/dev/null
  echo "CloudFront cache invalidated."
else
  echo "No CloudFront distribution with alias bayankhalighi.com found — skipping invalidation."
  echo "(If the site serves stale content, create one or set DISTRIBUTION_ID.)"
fi

echo "Deployed to https://bayankhalighi.com"
