FROM debian:stable-slim

ENV DEBIAN_FRONTEND=noninteractive

# Install ultra-minimal display manager tools and x11vnc
RUN apt-get update && apt-get install -y \
    xvfb \
    openbox \
    x11vnc \
    wget \
    curl \
    openjdk-21-jre \
    libxext6 libxrender1 libxtst6 libxi6 libfreetype6 fontconfig \
    python3 \
    git \
    && rm -rf /var/lib/apt/lists/*

# Clone noVNC for web browser compatibility
RUN git clone https://github.com/novnc/noVNC.git /opt/noVNC && \
    git clone https://github.com/novnc/websockify /opt/noVNC/utils/websockify

# Download the standalone Burp Suite package
RUN wget -O /opt/burpsuite.jar "https://portswigger.net/DownloadUpdate.ashx?Product=Community&Type=Jar"

EXPOSE 6080

# Automated background script to run your desktop canvas natively
RUN echo '#!/bin/bash\n\
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1\n\
Xvfb :1 -screen 0 1280x800x24 &\n\
export DISPLAY=:1\n\
sleep 1\n\
openbox-session &\n\
x11vnc -display :1 -nopw -listen localhost -forever &\n\
/opt/noVNC/utils/novnc_proxy --vnc localhost:5900 --listen 0.0.0.0:6080 &\n\
sleep 2\n\
java -jar /opt/burpsuite.jar\n\
wait' > /entrypoint.sh && chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]