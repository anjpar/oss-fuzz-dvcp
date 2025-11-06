FROM gcr.io/oss-fuzz-base/base-builder

# OSS-Fuzz/ClusterFuzzLite convention: build under /src
WORKDIR /src

# Copy the entire repository (including the .clusterfuzzlite directory)
COPY . /src

# Some base images include git/make; install explicitly to be safe
RUN apt-get update && apt-get install -y git make

# Ensure the build script is exactly where the runner expects it
COPY .clusterfuzzlite/build.sh /src/build.sh
RUN chmod +x /src/build.sh
