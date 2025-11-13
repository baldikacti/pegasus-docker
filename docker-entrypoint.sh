#!/bin/bash
set -e

# Function to shutdown condor
shutdown_condor() {
    echo "Shutting down Condor"
    condor_off -master
    echo "Done!"
}

# Set trap to call shutdown function on exit
trap shutdown_condor EXIT

# Start condor_master in the background
condor_master

# Wait a moment for condor to initialize
sleep 2

# Execute the command
"$@"
