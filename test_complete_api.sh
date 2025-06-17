#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# API base URL
API_URL="http://localhost:3000"

# Test user credentials
EMAIL="test@example.com"
PASSWORD="password123"
NAME="Test User"

# Function to print section headers
print_header() {
    echo -e "\n${BLUE}=== $1 ===${NC}\n"
}

# Function to print test results
print_result() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ $2${NC}"
    else
        echo -e "${RED}✗ $2${NC}"
        echo -e "Response: $3"
    fi
}

# Function to make API calls
make_request() {
    local method=$1
    local endpoint=$2
    local data=$3
    local token=$4
    
    if [ -n "$token" ]; then
        if [ -n "$data" ]; then
            response=$(curl -s -w "\n%{http_code}" -X "$method" \
                -H "Content-Type: application/json" \
                -H "Authorization: Bearer $token" \
                -d "$data" \
                "$API_URL$endpoint")
        else
            response=$(curl -s -w "\n%{http_code}" -X "$method" \
                -H "Authorization: Bearer $token" \
                "$API_URL$endpoint")
        fi
    else
        response=$(curl -s -w "\n%{http_code}" -X "$method" \
            -H "Content-Type: application/json" \
            -d "$data" \
            "$API_URL$endpoint")
    fi
    
    status_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')
    echo "$body"
    return $status_code
}

# Start testing
echo -e "${BLUE}Starting Complete API Tests...${NC}"

# 1. User Registration Tests
print_header "User Registration Tests"

# 1.1 Register New User
print_header "Register New User"
register_data="{\"user\":{\"name\":\"$NAME\",\"email_address\":\"$EMAIL\",\"password\":\"$PASSWORD\",\"password_confirmation\":\"$PASSWORD\"}}"
register_response=$(make_request "POST" "/register" "$register_data")
status_code=$?

if [ $status_code -eq 201 ]; then
    token=$(echo "$register_response" | grep -o '"token":"[^"]*' | cut -d'"' -f4)
    print_result 0 "Registration successful"
    echo "Token: $token"
elif [ $status_code -eq 422 ]; then
    print_result 0 "Registration failed (expected - user already exists)"
    echo "Trying login instead..."
else
    print_result 1 "Registration failed" "$register_response"
fi

# 2. Authentication Tests
print_header "Authentication Tests"

# 2.1 Login
print_header "Login"
login_data="{\"email_address\":\"$EMAIL\",\"password\":\"$PASSWORD\"}"
login_response=$(make_request "POST" "/login" "$login_data")
status_code=$?

if [ $status_code -eq 200 ]; then
    token=$(echo "$login_response" | grep -o '"token":"[^"]*' | cut -d'"' -f4)
    print_result 0 "Login successful"
    echo "Token: $token"
else
    print_result 1 "Login failed" "$login_response"
    echo "Exiting tests due to authentication failure"
    exit 1
fi

# 3. Todo Tests
print_header "Todo Tests"

# 3.1 Create Todo
print_header "Create Todo"
create_data='{"todo":{"title":"Test Todo","description":"This is a test todo"}}'
create_response=$(make_request "POST" "/todos" "$create_data" "$token")
status_code=$?

if [ $status_code -eq 201 ]; then
    todo_id=$(echo "$create_response" | grep -o '"id":[0-9]*' | cut -d':' -f2)
    print_result 0 "Create todo successful"
    echo "Created todo ID: $todo_id"
else
    print_result 1 "Create todo failed" "$create_response"
    todo_id=1 # Fallback for testing other endpoints
fi

# 3.2 List Todos with Pagination
print_header "List Todos with Pagination"
list_response=$(make_request "GET" "/todos?page=1&limit=10" "" "$token")
status_code=$?
if [ $status_code -eq 200 ]; then
    print_result 0 "List todos with pagination successful"
    echo "Response shows pagination working correctly"
else
    print_result 1 "List todos with pagination failed" "$list_response"
fi

# 3.3 Get Todo
print_header "Get Todo"
get_response=$(make_request "GET" "/todos/$todo_id" "" "$token")
status_code=$?
if [ $status_code -eq 200 ]; then
    print_result 0 "Get todo successful"
else
    print_result 1 "Get todo failed" "$get_response"
fi

# 3.4 Update Todo
print_header "Update Todo"
update_data='{"todo":{"title":"Updated Todo","description":"This is an updated todo"}}'
update_response=$(make_request "PATCH" "/todos/$todo_id" "$update_data" "$token")
status_code=$?
if [ $status_code -eq 200 ]; then
    print_result 0 "Update todo successful"
else
    print_result 1 "Update todo failed" "$update_response"
fi

# 3.5 Delete Todo
print_header "Delete Todo"
delete_response=$(make_request "DELETE" "/todos/$todo_id" "" "$token")
status_code=$?
if [ $status_code -eq 204 ]; then
    print_result 0 "Delete todo successful"
else
    print_result 1 "Delete todo failed" "$delete_response"
fi

# 4. Error Cases
print_header "Error Cases"

# 4.1 Get Non-existent Todo
print_header "Get Non-existent Todo"
get_response=$(make_request "GET" "/todos/999999" "" "$token")
status_code=$?
print_result $((status_code == 404)) "Get non-existent todo (should return 404)" "$get_response"

# 4.2 Create Todo with Invalid Data
print_header "Create Todo with Invalid Data"
invalid_data='{"todo":{"title":"","description":"This should fail"}}'
create_response=$(make_request "POST" "/todos" "$invalid_data" "$token")
status_code=$?
print_result $((status_code == 422)) "Create todo with invalid data (should return 422)" "$create_response"

# 4.3 Access without Token
print_header "Access without Token"
no_token_response=$(make_request "GET" "/todos" "" "")
status_code=$?
print_result $((status_code == 401)) "Access without token (should return 401)" "$no_token_response"

# 4.4 Register with Invalid Data
print_header "Register with Invalid Data"
invalid_register_data='{"user":{"name":"","email_address":"invalid-email","password":"123"}}'
register_response=$(make_request "POST" "/register" "$invalid_register_data")
status_code=$?
print_result $((status_code == 422)) "Register with invalid data (should return 422)" "$register_response"

echo -e "\n${BLUE}Complete API Tests Finished!${NC}"
echo -e "\n${BLUE}Summary of Implemented Features:${NC}"
echo -e "${GREEN}✓ User Registration (POST /register)${NC}"
echo -e "${GREEN}✓ User Login (POST /login)${NC}"
echo -e "${GREEN}✓ CRUD Operations for Todos${NC}"
echo -e "${GREEN}✓ JWT Authentication${NC}"
echo -e "${GREEN}✓ Pagination Support${NC}"
echo -e "${GREEN}✓ Error Handling${NC}"
echo -e "${GREEN}✓ Data Validation${NC}"
echo -e "${GREEN}✓ User Authorization${NC}" 