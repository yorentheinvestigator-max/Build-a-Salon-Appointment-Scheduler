#!/bin/bash

# Connect command for queries
PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

# Function to show services list
SHOW_SERVICES() {
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id;")
  echo "$SERVICES" | while IFS='|' read SERVICE_ID SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done
}

# Main flow
MAIN_MENU() {
  # Optional message parameter
  if [[ $1 ]]
  then
    echo -e "$1"
  fi

  # Display services before first prompt
  SHOW_SERVICES

  # Prompt for service selection
  echo -e "\nPlease enter the service_id for your desired service:"
  read SERVICE_ID_SELECTED

  # Validate service_id exists
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;")
  if [[ -z $SERVICE_NAME ]]
  then
    # If invalid, show list again
    MAIN_MENU "I could not find that service. What would you like today?"
    return
  fi

  # Prompt for phone
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE

  # Look up customer by phone
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE';")

  # If not found, prompt for name and insert customer
  if [[ -z $CUSTOMER_NAME ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")
  fi

  # Get customer_id
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';")

  # Prompt for time
  echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read SERVICE_TIME

  # Create appointment
  INSERT_APPT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")

  # Confirmation
  echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

# Run the main menu once; script must finish after tasks
MAIN_MENU
