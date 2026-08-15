FROM ubuntu:22.04
COPY --from=ghcr.io/prefix-dev/pixi:latest /usr/local/bin/pixi /bin/pixi

WORKDIR /app/COMPAS

# Copy only the source required to compile COMPAS and set up the python environment
COPY Makefile scripts/job_limit.sh ./
COPY --parents src/ compas_python_utils/ pyproject.toml pixi.lock README.md ./

# Install the locked pixi environment (C++ toolchain + native libs + python deps) and
# compile COMPAS using the pixi-provided toolchain, with portable (non -march=native)
# optimisation flags suitable for a container image
RUN \
  mkdir logs && \
  pixi install --locked --environment default && \
  pixi run --environment docker build

# Run COMPAS
ENTRYPOINT [ "pixi", "run", "--environment", "docker" ]
CMD [ "compas" ]
