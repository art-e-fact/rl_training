#!/bin/bash
# Entrypoint for Isaac Lab 2.3.2 headless container
# Initializes the environment and runs training or provided commands

set -e

# Export EULA acceptance
export ACCEPT_EULA=${ACCEPT_EULA:-Y}
export PRIVACY_CONSENT=${PRIVACY_CONSENT:-Y}
export OMNI_KIT_ACCEPT_EULA=${OMNI_KIT_ACCEPT_EULA:-YES}
export ISAACLAB_PATH=${ISAACLAB_PATH:-/workspace/isaaclab}
export ISAAC_SIM_PYTHON=${ISAAC_SIM_PYTHON:-/workspace/isaaclab/_isaac_sim/python.sh}

echo "[*] Initializing Isaac Lab environment..."

if command -v python >/dev/null 2>&1; then
    PYTHON="$(command -v python)"
elif [ -x "$ISAAC_SIM_PYTHON" ]; then
    PYTHON="$ISAAC_SIM_PYTHON"
elif [ -x "/isaac-sim/python.sh" ]; then
    PYTHON="/isaac-sim/python.sh"
elif [ -x "$ISAACLAB_PATH/isaaclab.sh" ]; then
    PYTHON="$ISAACLAB_PATH/isaaclab.sh -p"
else
    PYTHON=""
fi

if [ -n "$PYTHON" ]; then
    echo "[*] Using Python launcher: $PYTHON"

    if ! $PYTHON -c "import rl_training" 2>/dev/null; then
        echo "[*] Installing rl_training extension..."
        $PYTHON -m pip install -q -e ./source/rl_training
    fi

    exec "$@"
fi

# If we got here, Python isn't available - try running through bash directly
echo "[!] Warning: Python not found in standard locations"
echo "[*] Falling back to direct bash execution"
exec "$@"


