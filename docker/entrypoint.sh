#!/bin/bash
set -e

# Source the main ROS 2 installation
source "/opt/ros/humble/setup.bash"

# Source the compiled local workspace if it exists
if [ -f "/home/developer/workspace_ws/install/setup.bash" ]; then
    source "/home/developer/workspace_ws/install/setup.bash"
fi

exec "$@"