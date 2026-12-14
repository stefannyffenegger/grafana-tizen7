# Official Grafana server + frontend rebuilt for Chromium 94 (Samsung Tizen 7 signage)
ARG GRAFANA_VERSION
FROM grafana/grafana:${GRAFANA_VERSION}
ARG GRAFANA_VERSION
USER root
RUN rm -rf /usr/share/grafana/public/build
ADD grafana-${GRAFANA_VERSION}-tizen7-public-build.tar.gz /usr/share/grafana/public/
USER grafana
