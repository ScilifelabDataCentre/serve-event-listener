ARG PYTHON_IMAGE=python:3.12.16-alpine3.23
FROM ${PYTHON_IMAGE}
LABEL maintainer="serve@scilifelab.se"

# create non-root user
RUN addgroup -S -g 101 serve && adduser -S -u 100 -G serve serve

WORKDIR /app

COPY requirements.txt /app/requirements.txt

# install runtime deps (unversioned to avoid Alpine repo rotation breakage)
# hadolint ignore=DL3018
RUN apk upgrade --no-cache \
 && apk add --no-cache curl jq \
 && python3 -m pip install --no-cache-dir -r requirements.txt \
 && python3 -m pip check \
 && python3 -m pip uninstall --yes pip \
 && rm -rf /usr/local/lib/python3.12/ensurepip \
 && rm requirements.txt

# copy source with correct ownership, owned by non-root user
COPY --chown=serve:serve serve_event_listener/ /app/serve_event_listener/

ENV PYTHONPATH=/app

USER 100:101

# run the package module so imports resolve properly
ENTRYPOINT ["python3", "-m", "serve_event_listener.main"]
# sensible defaults; can override container.args
CMD ["--namespace", "default", "--label-selector", "type=app"]
