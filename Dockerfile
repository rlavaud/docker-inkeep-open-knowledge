FROM node:24-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends git ca-certificates curl \
  && rm -rf /var/lib/apt/lists/*

ARG OK_VERSION=1.3.5
RUN npm install -g @inkeep/open-knowledge@${OK_VERSION}

ENV PORT=8080 \
    OK_BIND=0.0.0.0

WORKDIR /openknowledge
EXPOSE 8080

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
