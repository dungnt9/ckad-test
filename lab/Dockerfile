FROM registry.k8s.io/kubectl:v1.37.0 AS kubectl
FROM alpine/helm:3.19.0 AS helm

FROM docker:29.10.2-dind
RUN apk add --no-cache bash bash-completion coreutils curl findutils gawk git grep \
      jq lsof nano ncurses openssl procps python3 sed socat ttyd vim yq
COPY --from=kubectl /bin/kubectl /usr/local/bin/kubectl
COPY --from=helm /usr/bin/helm /usr/local/bin/helm

# Exam content: https://github.com/TiPunchLabs/ckad-dojo (CC BY-NC-SA 4.0), pinned.
ARG DOJO_COMMIT=c03c4a08826b3c15c9ab6280319dfc5b6e486b9b
RUN git init -q /opt/ckad-dojo && cd /opt/ckad-dojo \
 && git fetch -q --depth 1 https://github.com/TiPunchLabs/ckad-dojo.git "$DOJO_COMMIT" \
 && git checkout -q FETCH_HEAD \
 && mv scripts/ckad-score.sh scripts/ckad-score-upstream.sh
COPY score.sh /opt/ckad-dojo/scripts/ckad-score.sh
COPY labctl entrypoint.sh /usr/local/bin/
COPY bashrc /root/.bashrc
COPY vimrc /root/.vimrc
RUN chmod +x /usr/local/bin/labctl /usr/local/bin/entrypoint.sh /opt/ckad-dojo/scripts/*.sh
WORKDIR /opt/ckad-dojo
ENTRYPOINT ["entrypoint.sh"]
