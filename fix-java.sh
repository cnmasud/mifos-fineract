#!/bin/bash

echo "================================================"
echo "Fixing Java Version for Apache Fineract"
echo "================================================"
echo ""

# Install Java 17
echo "Installing Java 17..."
sudo apt-get update
sudo apt-get install -y openjdk-17-jdk

# Set Java 17 as default
echo ""
echo "Setting Java 17 as default..."
sudo update-alternatives --set java /usr/lib/jvm/java-17-openjdk-amd64/bin/java
sudo update-alternatives --set javac /usr/lib/jvm/java-17-openjdk-amd64/bin/javac

# Verify Java version
echo ""
echo "Current Java version:"
java -version

# Set JAVA_HOME
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
echo "JAVA_HOME set to: $JAVA_HOME"

echo ""
echo "================================================"
echo "Java 17 installed and configured!"
echo "================================================"
echo ""
echo "Now retry the build with:"
echo "  cd /workspaces/bank-cms/fineract"
echo "  ./gradlew clean bootJar -x test -x integrationTest"
