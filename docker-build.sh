#!/bin/bash
TYPE=$1
if [ -z "$TYPE" ]; then
  echo "TYPE argument is missing: prod, test"
  exit 1
fi

echo "🚀 Building Halyk Ambassador Frontend for $TYPE environment..."

case $TYPE in
  prod)
    echo "🏭 Building and pushing PRODUCTION image"
    docker buildx build --platform linux/amd64 \
      --build-arg API_URL="https://halyk-ambassador.rekassa.kz" \
      --build-arg IMAGEBAN_API_KEY="Wc84JmLHESh3n4B1MnbV" \
      -f Dockerfile \
      -t registry.gitlab.com/comrun/kassa.com.kz/rekassa-cloud/apps/halyk-ambassador/halyk-ambassador-frontend-app:latest-prod \
      --push .
    echo "✅ Production image pushed successfully"
    ;;
  test)
    echo "🧪 Building and pushing TEST image"
    docker buildx build --platform linux/amd64 \
      --build-arg API_URL="https://halyk-ambassador-test.rekassa.kz" \
      --build-arg IMAGEBAN_API_KEY="Wc84JmLHESh3n4B1MnbV" \
      -f Dockerfile \
      -t registry.gitlab.com/comrun/kassa.com.kz/rekassa-cloud/apps/halyk-ambassador/halyk-ambassador-frontend-app:latest-test \
      --push .
    echo "✅ Test image pushed successfully"
    ;;
  *)
    echo "❌ Invalid TYPE: $TYPE. Use: prod, test, or local"
    exit 1
    ;;
esac
