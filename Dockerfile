FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y nginx tor openssh-server \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash onion && echo "onion:onion" | chpasswd \
    && mkdir -p /run/sshd && ssh-keygen -A

COPY index.html /var/www/html/index.html
COPY nginx.conf /etc/nginx/nginx.conf
COPY sshd_config /etc/ssh/sshd_config
COPY torrc /etc/tor/torrc

CMD /usr/sbin/sshd && nginx && tor -f /etc/tor/torrc
