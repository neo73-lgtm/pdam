#!/bin/bash
set -e

# Install Flutter SDK jika belum ada
if [ ! -d "_flutter" ]; then
  echo "Installing Flutter SDK..."
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable _flutter
fi

export PATH="$PATH:$(pwd)/_flutter/bin"

flutter config --enable-web --no-analytics
flutter pub get
flutter build web --release
