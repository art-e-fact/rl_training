# Use NVIDIA's pre-built Isaac Lab 2.3.2 headless container
# This is the minimal image designed for headless training (no GUI/X11)
# Python 3.11 and Isaac Lab are pre-installed and accessible via isaaclab.sh
FROM nvcr.io/nvidia/isaac-lab:2.3.2

# Set mandatory Omniverse/Isaac Sim environment variables
ENV ACCEPT_EULA=Y \
    PRIVACY_CONSENT=Y \
    OMNI_KIT_ACCEPT_EULA=YES

# W&B API key for logging (SECURITY WARNING: baked into image, rotate key after run)
# TODO: Switch to platform-injected secret in production
ENV WANDB_API_KEY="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"

# Use online mode for W&B (offline fallback handled by W&B SDK)
ENV WANDB_MODE=online

# Suppress verbose Omniverse warnings
ENV OMNI_LOG_LEVEL=warn

ENV ISAACLAB_PATH=/workspace/isaaclab
ENV ISAAC_SIM_PYTHON=/workspace/isaaclab/_isaac_sim/python.sh

# Set working directory for the training repo
WORKDIR /workspace/rl_training

RUN printf '%s\n' '#!/bin/sh' 'exec "$ISAAC_SIM_PYTHON" "$@"' > /usr/local/bin/python \
    && chmod +x /usr/local/bin/python \
    && ln -sf /usr/local/bin/python /usr/local/bin/python3 \
    && printf '%s\n' '#!/bin/sh' 'exec /usr/local/bin/python /workspace/isaaclab/_isaac_sim/kit/python/bin/artefacts "$@"' > /usr/local/bin/artefacts \
    && chmod +x /usr/local/bin/artefacts

# Copy the entire repository into the container
# .dockerignore excludes: logs/, wandb/, outputs/, .git/, __pycache__, etc.
COPY . .

# Copy and make executable the entrypoint script
# This handles environment setup and runtime installation if needed
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Use the entrypoint script for environment initialization
ENTRYPOINT ["/entrypoint.sh"]

# Default command: bash (can be overridden: docker run <image> python train.py ...)
# CMD ["/bin/bash"]

RUN if command -v python >/dev/null 2>&1; then \
        python -m pip install artefacts-cli "rsl-rl-lib==5.0.1"; \
    else \
        echo "No compatible Python installer found in base image" >&2; \
        exit 1; \
    fi
CMD artefacts run $ARTEFACTS_JOB_NAME

