#!/usr/bin/bash

# Check if pigpiod is running, and start it if not
if ! pgrep -x "pigpiod" > /dev/null; then
    echo "pigpiod not running, starting it..."
    sudo pigpiod
    sleep 1
fi

# GPIO pin number
gpio_pin=17

# JSON status file
status_file="/home/pi/allsky/tmp/extra/dew_status.json"

# Ensure the output directory exists
mkdir -p "$(dirname "$status_file")"

# Function to read GPIO pin state
read_gpio_state() {
    gpio_state=$(pigs r "$gpio_pin")
}

# Function to toggle GPIO pin state
toggle_gpio_state() {
    pigs w "$gpio_pin" "$((1 - gpio_state))"
    gpio_state=$(pigs r "$gpio_pin")
}

# Function to write the new state to the JSON file
write_status_to_file() {
    cat > "$status_file" <<EOF
{
  "HS_DEW_STATUS": {
    "value": "$gpio_state",
    "expires": 600
  }
}
EOF
}

# Read current GPIO pin state
read_gpio_state

# Toggle GPIO pin state
toggle_gpio_state

# Write the new state to the JSON file
write_status_to_file

# Print the result
echo "Heater state toggled. New state: $gpio_state"
