#!/bin/bash

echo "=== Checking System Requirements ==="
echo ""

echo "Java version:"
java -version 2>&1 | head -n 1

echo ""
echo "Node.js version:"
if command -v node &> /dev/null; then
    node --version
else
    echo "Node.js not installed"
fi

echo ""
echo "npm version:"
if command -v npm &> /dev/null; then
    npm --version
else
    echo "npm not installed"
fi

echo ""
echo "MySQL status:"
if command -v mysql &> /dev/null; then
    mysql --version
else
    echo "MySQL not installed"
fi

echo ""
echo "Git version:"
git --version
