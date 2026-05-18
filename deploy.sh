#!/usr/bin/env bash
# Deploy laimoon.com static HTML to S3 (default AWS CLI profile).
#
# Discovered via AWS CLI:
#   Bucket:     laimoon-static-site  (eu-west-1)
#   CloudFront: E2G8D1N72DT8EC      (laimoon.com, www.laimoon.com)
#   Origin:     laimoon-static-site.s3.eu-west-1.amazonaws.com

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

BUCKET="laimoon-static-site"
REGION="eu-west-1"
CLOUDFRONT_DISTRIBUTION_ID="E2G8D1N72DT8EC"
AWS_PROFILE="${AWS_PROFILE:-default}"

echo "==> AWS identity (profile: ${AWS_PROFILE})"
aws sts get-caller-identity --profile "$AWS_PROFILE"

echo "==> Verifying bucket s3://${BUCKET}/ (${REGION})"
aws s3api head-bucket --bucket "$BUCKET" --profile "$AWS_PROFILE"

echo "==> Uploading HTML files"
while IFS= read -r -d '' file; do
  key="${file#./}"
  echo "    ${key}"
  aws s3 cp "$file" "s3://${BUCKET}/${key}" \
    --profile "$AWS_PROFILE" \
    --region "$REGION" \
    --content-type "text/html; charset=utf-8" \
    --cache-control "public, max-age=300"
done < <(find . -type f -name '*.html' \
  ! -path './.git/*' \
  -print0)

echo "==> Invalidating CloudFront (${CLOUDFRONT_DISTRIBUTION_ID})"
INVALIDATION_ID=$(aws cloudfront create-invalidation \
  --profile "$AWS_PROFILE" \
  --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" \
  --paths "/*" \
  --query "Invalidation.Id" \
  --output text)

echo "==> Done"
echo "    S3:           s3://${BUCKET}/"
echo "    CloudFront:   ${CLOUDFRONT_DISTRIBUTION_ID}"
echo "    Invalidation: ${INVALIDATION_ID}"
