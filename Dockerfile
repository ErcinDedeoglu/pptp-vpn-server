FROM ubuntu:22.04
LABEL maintainer="Ercin Dedeoglu <e.dedeoglu@gmail.com>"
LABEL description="PPTP VPN Server - Legacy Protocol (Consider using WireGuard or OpenVPN for better security)"
LABEL version="2.0"

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        pptpd \
        iptables \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY ./etc/pptpd.conf /etc/pptpd.conf
COPY ./etc/ppp/pptpd-options /etc/ppp/pptpd-options

COPY entrypoint.sh /entrypoint.sh
RUN chmod 0700 /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["pptpd", "--fg"]
