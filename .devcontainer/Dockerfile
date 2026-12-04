FROM ghcr.io/cirruslabs/flutter@sha256:46691e311715845de03a3ba4753a475476936805b29431b1f00f1816981033f8

# Version de Flutter commune à toute l'équipe
ARG FLUTTER_VERSION=3.47.6

RUN git config --global --add safe.directory '*' \
 && FLUTTER_DIR="$(dirname "$(dirname "$(readlink -f "$(which flutter)")")")" \
 && git -C "$FLUTTER_DIR" fetch --tags \
 && git -C "$FLUTTER_DIR" checkout "$FLUTTER_VERSION" \
 && flutter --version