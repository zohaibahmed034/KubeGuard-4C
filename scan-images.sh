#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to scan image
scan_image() {
    local image=$1
    echo -e "${YELLOW}Scanning image: $image${NC}"
    
    # Get vulnerability count
    local vuln_count=$(trivy image --severity HIGH,CRITICAL --format json $image 2>/dev/null | jq '.Results[0].Vulnerabilities | length' 2>/dev/null || echo "0")
    
    if [ "$vuln_count" -eq 0 ]; then
        echo -e "${GREEN}✓ No HIGH/CRITICAL vulnerabilities found${NC}"
        return 0
    else
        echo -e "${RED}✗ Found $vuln_count HIGH/CRITICAL vulnerabilities${NC}"
        return 1
    fi
}

# Scan multiple images
images=("nodegoat:vulnerable" "nodegoat:secure" "nginx:1.21-alpine")

for image in "${images[@]}"; do
    scan_image $image
    echo "---"
done
