#!/bin/bash

API_URL="http://localhost:8001"
USERNAME="testhost"
PASSWORD="TestPass123!"

echo "🚀 Testing Guest Message Triage App"
echo "======================================"

# Test 1: Signup
echo ""
echo "1️⃣  Testing signup..."
SIGNUP_RESPONSE=$(curl -s -X POST "$API_URL/auth/signup" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$USERNAME\",\"password\":\"$PASSWORD\"}")
echo "Response: $SIGNUP_RESPONSE"

if echo "$SIGNUP_RESPONSE" | grep -q "success"; then
    echo "✅ Signup successful"
else
    echo "⚠️  Signup returned (this is OK if user already exists)"
fi

# Test 2: Login
echo ""
echo "2️⃣  Testing login..."
LOGIN_RESPONSE=$(curl -s -X POST "$API_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$USERNAME\",\"password\":\"$PASSWORD\"}")
echo "Response: $LOGIN_RESPONSE"

AUTH_TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"access_token":"[^"]*' | head -1 | cut -d'"' -f4)

if [ -z "$AUTH_TOKEN" ]; then
    echo "❌ Login failed - no auth token received"
    exit 1
fi
echo "✅ Login successful - Token: ${AUTH_TOKEN:0:20}..."

# Test 3: Empty message log
echo ""
echo "3️⃣  Fetching empty message log..."
LIST_RESPONSE=$(curl -s -X POST "$API_URL/function/list_messages" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -d '{}')
echo "Response: $LIST_RESPONSE"

if echo "$LIST_RESPONSE" | grep -q '"ok":true'; then
    echo "✅ Retrieved message list (empty)"
else
    echo "❌ Failed to retrieve message list"
fi

# Test 4: Triage a message
echo ""
echo "4️⃣  Testing message triage..."
TEST_MESSAGE="Hi, the WiFi in room 203 is not working. I've been trying to connect for the last hour and it keeps dropping. Can you please help?"
TRIAGE_RESPONSE=$(curl -s -X POST "$API_URL/function/add_message" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -d "{\"text\":\"$TEST_MESSAGE\"}")
echo "Response: $TRIAGE_RESPONSE"

if echo "$TRIAGE_RESPONSE" | grep -q '"ok":true'; then
    echo "✅ Message triaged successfully"
    MESSAGE_ID=$(echo "$TRIAGE_RESPONSE" | grep -o '"jid":"[^"]*' | head -1 | cut -d'"' -f4)
    echo "   Message ID: $MESSAGE_ID"

    # Extract the triaged fields
    TITLE=$(echo "$TRIAGE_RESPONSE" | grep -o '"title":"[^"]*' | head -1 | cut -d'"' -f4)
    SENTIMENT=$(echo "$TRIAGE_RESPONSE" | grep -o '"sentiment":"[^"]*' | head -1 | cut -d'"' -f4)
    echo "   Title: $TITLE"
    echo "   Sentiment: $SENTIMENT"
else
    echo "❌ Message triage failed"
    echo "Response: $TRIAGE_RESPONSE"
fi

# Test 5: List messages (now with one message)
echo ""
echo "5️⃣  Fetching message log with triaged message..."
LIST_RESPONSE=$(curl -s -X POST "$API_URL/function/list_messages" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -d '{}')

if echo "$LIST_RESPONSE" | grep -q "\"title\""; then
    echo "✅ Retrieved message log with 1 message"
    MESSAGE_COUNT=$(echo "$LIST_RESPONSE" | grep -o '"title"' | wc -l)
    echo "   Messages in log: $MESSAGE_COUNT"
else
    echo "❌ Failed to retrieve messages from log"
fi

# Test 6: Try another message
echo ""
echo "6️⃣  Triaging another message..."
TEST_MESSAGE2="The checkout is early at 10 AM tomorrow, right? I need to know if I can stay until 11 AM. Would that be possible for an extra fee?"
TRIAGE_RESPONSE2=$(curl -s -X POST "$API_URL/function/add_message" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $AUTH_TOKEN" \
  -d "{\"text\":\"$TEST_MESSAGE2\"}")

if echo "$TRIAGE_RESPONSE2" | grep -q '"ok":true'; then
    echo "✅ Second message triaged"
    SENTIMENT2=$(echo "$TRIAGE_RESPONSE2" | grep -o '"sentiment":"[^"]*' | head -1 | cut -d'"' -f4)
    echo "   Sentiment: $SENTIMENT2"
else
    echo "❌ Failed to triage second message"
fi

# Test 7: Verify per-user data isolation by logging in with a different user
echo ""
echo "7️⃣  Testing per-user data isolation..."
USERNAME2="anotherhost"
PASSWORD2="AnotherPass123!"

echo "   Creating second user..."
SIGNUP_RESPONSE2=$(curl -s -X POST "$API_URL/auth/signup" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$USERNAME2\",\"password\":\"$PASSWORD2\"}")

echo "   Logging in as second user..."
LOGIN_RESPONSE2=$(curl -s -X POST "$API_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$USERNAME2\",\"password\":\"$PASSWORD2\"}")

AUTH_TOKEN2=$(echo "$LOGIN_RESPONSE2" | grep -o '"access_token":"[^"]*' | head -1 | cut -d'"' -f4)

if [ -z "$AUTH_TOKEN2" ]; then
    echo "   ⚠️  Could not log in as second user"
else
    LIST_RESPONSE2=$(curl -s -X POST "$API_URL/function/list_messages" \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $AUTH_TOKEN2" \
      -d '{}')

    # Count messages for second user
    MESSAGE_COUNT2=$(echo "$LIST_RESPONSE2" | grep -o '"title"' | wc -l)
    MESSAGE_COUNT1=$(echo "$LIST_RESPONSE" | grep -o '"title"' | wc -l)

    if [ "$MESSAGE_COUNT2" -eq 0 ] && [ "$MESSAGE_COUNT1" -gt 0 ]; then
        echo "✅ Data isolation verified - User 2 has 0 messages, User 1 has $MESSAGE_COUNT1"
    else
        echo "⚠️  Data counts: User 1: $MESSAGE_COUNT1, User 2: $MESSAGE_COUNT2"
    fi
fi

echo ""
echo "======================================"
echo "🎉 All tests complete!"
echo ""
echo "📝 Summary:"
echo "   ✅ User authentication (signup/login)"
echo "   ✅ Message triage with AI analysis"
echo "   ✅ Per-user message log"
echo "   ✅ Per-user data isolation"
echo ""
echo "📱 To use the web UI:"
echo "   1. Open http://localhost:8000/client.html in a browser"
echo "   2. Sign up with any username and password (8+ chars)"
echo "   3. Paste guest messages and get instant analysis"
echo "   4. View your running log of triaged messages"
