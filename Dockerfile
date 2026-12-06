# syntax=docker/dockerfile:1.6
# Multi-stage build for a minimal iso20022-bank-profile-mcp image.
#
# The container runs the FastMCP clearing-profile server over stdio so an MCP
# client can launch it directly with
# ``docker run -i --rm iso20022-bank-profile-mcp``.
#
# NOTE: this server is fully local and closed-world. It has NO sub-servers and
# opens NO network sockets: every tool (``list_profiles``, ``get_profile``,
# ``lint_payload``, ``validate_profile_definition``) computes from the bundled
# clearing-profile data, so no additional servers need to be present at
# runtime. (Sub-servers are not applicable to this image.)

FROM python:3.15-slim@sha256:65a65fc7b30b06cb6df4930fd4650697cb23f4c2698ab81fc87e4b031bc36928 AS builder

WORKDIR /build

ENV PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# pyproject.toml carries ``readme = "README.md"``, so README.md must be
# present at build-time for the wheel build to resolve the package
# metadata. The bundled clearing-profile JSON ships inside the package tree.
COPY pyproject.toml README.md ./
COPY requirements/runtime.txt ./requirements/runtime.txt
COPY iso20022_bank_profile_mcp ./iso20022_bank_profile_mcp

# Every dependency, and the poetry-core build backend, comes from the
# hash-pinned requirements/runtime.txt, so the build installs nothing
# unpinned (OpenSSF Scorecard Pinned-Dependencies). The package is built
# from this checkout without build isolation and installed with --no-deps
# on top, into a self-contained virtualenv.
RUN python -m venv /opt/venv \
    && /opt/venv/bin/pip install --require-hashes -r requirements/runtime.txt \
    && /opt/venv/bin/pip wheel --no-deps --no-build-isolation --wheel-dir /tmp/wheel . \
    && /opt/venv/bin/pip install --no-deps /tmp/wheel/*.whl \
    && /opt/venv/bin/pip check \
    && rm -rf /tmp/wheel


FROM python:3.15-slim@sha256:65a65fc7b30b06cb6df4930fd4650697cb23f4c2698ab81fc87e4b031bc36928

LABEL org.opencontainers.image.title="iso20022-bank-profile-mcp" \
      org.opencontainers.image.description="Local MCP server that manages, validates, and serves bank-specific ISO 20022 clearing profiles and rule packs." \
      org.opencontainers.image.source="https://github.com/sebastienrousseau/iso20022-bank-profile-mcp" \
      org.opencontainers.image.licenses="Apache-2.0 OR MIT"

# Non-root user (MCP clients launch the container with stdio; no extra
# privileges needed).
RUN groupadd --system mcp && useradd --system --gid mcp --home /home/mcp mcp \
    && mkdir -p /home/mcp \
    && chown -R mcp:mcp /home/mcp

COPY --from=builder /opt/venv /opt/venv
ENV PATH=/opt/venv/bin:$PATH \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

USER mcp
WORKDIR /home/mcp

# A non-zero exit here means an import / dependency mismatch; the MCP
# client will see it before the first tool call.
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "import iso20022_bank_profile_mcp.server" || exit 1

ENTRYPOINT ["iso20022-bank-profile-mcp"]
