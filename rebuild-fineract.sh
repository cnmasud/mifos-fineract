#!/bin/bash

echo "Cleaning Fineract build artifacts and Gradle cache..."
echo "======================================================"

cd /workspaces/bank-cms/fineract

# Stop any running Gradle daemons
./gradlew --stop

# Clean build directories
rm -rf build/
rm -rf buildSrc/build/
rm -rf .gradle/
rm -rf ~/.gradle/caches/

# Clean all subproject build directories
find . -type d -name "build" -exec rm -rf {} + 2>/dev/null || true

echo ""
echo "Setting Java 17 environment..."
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH

echo "Current Java version:"
java -version

echo ""
echo "Starting fresh build..."
./gradlew clean bootJar -x test

echo ""
echo "Build complete!"
