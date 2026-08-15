FROM ubuntu:22.04
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR /app/COMPAS

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
  g++ \
  libhdf5-serial-dev \
  libboost-all-dev \
  libgsl-dev \
  make \
  zip \
  && rm -rf /var/lib/apt/lists/*

# Copy only the source required to compile COMPAS and set up the python environment
COPY Makefile scripts/job_limit.sh ./
COPY --parents src/ compas_python_utils/ pyproject.toml uv.lock README.md ./

RUN mkdir obj bin logs

ENV COMPAS_ROOT_DIR=/app/COMPAS UV_NO_DEV=1
RUN uv sync --locked

# Compile COMPAS
WORKDIR /app/COMPAS
RUN make DOCKER_BUILD=1 -j"$(./job_limit.sh)"

# Run COMPAS
CMD [ "./COMPAS" ]
