#!/bin/bash

echo "🧪 Tests de l'API Gateway"
echo "========================"
echo ""

KONG_PROXY="http://localhost:8000"

# Test 1: Orders v1
echo "1️⃣  Test Orders v1"
echo "   GET $KONG_PROXY/v1/orders"
curl -s $KONG_PROXY/v1/orders | jq '.' | head -20
echo ""
echo ""

# Test 2: Orders v2
echo "2️⃣  Test Orders v2"
echo "   GET $KONG_PROXY/v2/orders"
curl -s $KONG_PROXY/v2/orders | jq '.' | head -20
echo ""
echo ""

# Test 3: Payments
echo "3️⃣  Test Payments"
echo "   GET $KONG_PROXY/v1/payments"
curl -s $KONG_PROXY/v1/payments | jq '.' | head -20
echo ""
echo ""

# Test 4: Versioning
echo "4️⃣  Test Versioning"
echo "   GET $KONG_PROXY/v1/orders/version"
curl -s $KONG_PROXY/v1/orders/version | jq '.'
echo "   GET $KONG_PROXY/v2/orders/version"
curl -s $KONG_PROXY/v2/orders/version | jq '.'
echo ""
echo ""

# Test 5: Correlation ID
echo "5️⃣  Test Correlation ID"
echo "   GET $KONG_PROXY/v1/orders (avec headers)"
curl -s -v $KONG_PROXY/v1/orders 2>&1 | grep -i "correlation\|request-id" | head -5
echo ""
echo ""

# Test 6: Canary Routing
echo "6️⃣  Test Canary Routing (10 requêtes)"
for i in {1..10}; do
    echo -n "   Requête $i: "
    curl -s $KONG_PROXY/canary/orders/version | jq -r '.version'
done
echo ""
echo ""

echo "✅ Tests terminés!"

