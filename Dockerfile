# Flutter Web Multi-stage Build
# Build stage
FROM ubuntu:20.04 AS build

ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    unzip \
    xz-utils \
    ca-certificates \
    build-essential \
    libglu1-mesa \
    dnsutils \
    iputils-ping \
  && rm -rf /var/lib/apt/lists/*

# Install Flutter (shallow clone)
RUN git clone https://github.com/flutter/flutter.git -b stable --depth 1 /flutter
ENV PATH="/flutter/bin:/flutter/bin/cache/dart-sdk/bin:$PATH"

WORKDIR /app

# Copy dependency files and fetch packages early to leverage Docker cache
COPY pubspec.* ./

# Test network connectivity and DNS
RUN ping -c 1 google.com || echo "Network test failed" && \
    nslookup pub.dev || echo "DNS lookup failed"

# Configure Flutter and retry pub get if needed
RUN flutter config --no-analytics && \
    flutter precache --web && \
    (flutter pub get || (sleep 5 && flutter pub get) || (sleep 10 && flutter pub get))

# Copy source code
COPY . .

# Create non-root user for Flutter and set permissions
RUN useradd --create-home --shell /bin/bash flutteruser && \
    chown -R flutteruser:flutteruser /flutter /app
USER flutteruser

# Build argument for API URL
ARG API_URL=""
ENV API_URL=${API_URL}

# Build argument for IMAGEBAN API key
ARG IMAGEBAN_API_KEY=""
ENV IMAGEBAN_API_KEY=${IMAGEBAN_API_KEY}

# Build Flutter web with API URL and IMAGEBAN_API_KEY passed as compile-time defines
RUN flutter build web --release --no-wasm-dry-run \
    --dart-define=API_URL=${API_URL} \
    --dart-define=IMAGEBAN_API_KEY=${IMAGEBAN_API_KEY}

# Production stage with Nginx
FROM nginx:alpine AS runtime

# Copy custom nginx proxy configuration
COPY nginx-proxy.conf /etc/nginx/conf.d/default.conf

# Copy Flutter web build
COPY --from=build /app/build/web /usr/share/nginx/html

# Healthcheck endpoint
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://localhost/health || exit 1

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
