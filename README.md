# HackOS Container 🚀

A hyper-minimal, lightweight penetration testing environment based on **Debian Linux**. This setup runs an isolated graphical interface inside a Docker container and streams the display directly to your host machine's web browser using **Xvfb, Openbox, and noVNC**.

It comes pre-configured with **Java 21** and the **Burp Suite Community Edition** standalone framework, completely bypassing complex X11 display-forwarding configurations on macOS.

---

## 🛠️ Prerequisites

Before launching, ensure you have the following software installed on your host machine:

- **Docker Desktop** (with the graphical dashboard running)
- **Git** installed on your terminal

---

## 📂 Repository Structure

Your project folder structure should look like this:

```text
hackos-container/
├── .gitignore
├── Dockerfile
└── README.md
```

---

## 📝 Configuration Files

### 1. The `Dockerfile`

Create a file named `Dockerfile` (no extension) and paste the following blueprint:

```dockerfile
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
```

### 2. The `.gitignore`

Create a file named `.gitignore` to prevent tracking Burp Suite cache, local configurations, or state backups:

```text
# Ignore Burp Suite auto-saved states and backups
*.state
*.bak
burp_*.log

# Ignore OS-specific files
.DS_Store
Thumbs.db

# Ignore any local configurations or downloads
/tmp/
```

---

## 🚀 Execution Guide

### Step 1: Build the Container Image

Open your terminal inside the `hackos-container` folder and run the build command:

```bash
docker build -t debian-burp-gui .
```

Once completed, the image template will appear in the **Images** panel of your **Docker Desktop** app.

### Step 2: Run via Docker Desktop GUI

1. Open **Docker Desktop** and navigate to the **Images** tab.
2. Locate `debian-burp-gui` and click the blue **Run** button.
3. Expand the **Optional settings** drop-down panel.
4. Set **Container name** to: `burp-workspace`
5. Map the container port `6080` to your host local port **`6080`**.
6. Click **Run**.

### Step 3: Access the Workspace GUI

Open any web browser on your computer and navigate to:

👉 **`http://localhost:6080/vnc.html`**

Click the blue **Connect** button. A clean, minimal Linux canvas environment will render directly inside your browser tab, automatically spinning up the Burp Suite UI.

---

## 🐙 Deploying to GitHub

To push this setup to your GitHub repository, run the following commands inside your local project folder:

```bash
# Initialize local repo and save initial snapshot
git init -b main
git add .
git commit -m "Initial commit: Minimal Debian GUI environment with noVNC and Burp Suite"

# Link to your remote GitHub repository (replace with your actual GitHub path)
git remote add origin https://github.com/YOUR-USERNAME/hackos-container.git

# Upload your files to the cloud
git push -u origin main
```