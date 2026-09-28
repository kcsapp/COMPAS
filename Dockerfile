FROM ubuntu:24.04
COPY --from=ghcr.io/prefix-dev/pixi:0.81.0-noble /usr/local/bin/pixi /bin/pixi

# Install CA certificates
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y ca-certificates=20260601~24.04.1 --no-install-recommends && rm -rf /var/lib/apt/lists/*

WORKDIR /app/COMPAS

# Copy only the source required to compile COMPAS and set up the python environment
COPY --parents src/ compas_python_utils/ scripts/ pyproject.toml pixi.lock README.md ./

RUN mkdir logs

# Install the locked pixi environment (C++ toolchain + native libs + python deps)
RUN pixi install --locked --environment default

# Compile COMPAS using the pixi-provided toolchain, with portable (non -march=native)
# optimisation flags suitable for a container image
RUN pixi run --environment docker build

# Run COMPAS
ENTRYPOINT [ "pixi", "run", "--environment", "docker", "--no-progress", "-q" ]
CMD [ "COMPAS" ]
