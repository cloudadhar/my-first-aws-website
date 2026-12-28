#!/bin/bash
# ------------------------------------------------------------------
#  Two-Day Hands-On AWS Workshop
#  Topic   : Your First Day on AWS
#            Launch Your First EC2 Server & Host a Website
#  Speaker : Gangadhar Ure, Founder - CloudAdhar
#            Cloud & DevSecOps Lead at Wolters Kluwer
#  Date    : 29 December 2026, 10:00 AM to 12:00 PM
#  Venue   : Indira College of Engineering & Management, Pune
#  Host    : AWS Student Builder Group
# ------------------------------------------------------------------
# Paste this whole file into: Launch instance > Advanced details > User data
# It runs once, as root, the first time the server starts.

# The website to host (a public GitHub repo with a "website" folder)
REPO_URL="https://github.com/cloudadhar/my-first-aws-website.git"

WEB_ROOT="/var/www/html"
exec > >(tee -a /var/log/user-data.log) 2>&1
echo "=== Setup started: $(date) ==="

# Try a command up to 5 times, in case the network is slow
retry() {
  for i in 1 2 3 4 5; do
    "$@" && return 0
    echo "Attempt $i failed: $*"
    sleep 5
  done
  return 1
}

# 1. Install the web server (Apache) and Git
if command -v dnf >/dev/null; then        # Amazon Linux 2023
  WEB_SERVICE="httpd"
  retry dnf install -y httpd git
else                                      # Ubuntu
  WEB_SERVICE="apache2"
  export DEBIAN_FRONTEND=noninteractive
  retry apt-get update
  retry apt-get install -y apache2 git
fi

# 2. Start the web server now, and on every reboot
systemctl enable --now "$WEB_SERVICE"

# 3. Download the website from GitHub and copy it to the web folder
mkdir -p "$WEB_ROOT"
rm -rf /tmp/site
export GIT_TERMINAL_PROMPT=0
if retry git clone --depth 1 "$REPO_URL" /tmp/site && [ -f /tmp/site/website/index.html ]; then
  cp -r /tmp/site/website/. "$WEB_ROOT/"
  echo "Website copied from $REPO_URL"
else
  echo "Could not download the website. Using a simple page instead."
  cat > "$WEB_ROOT/index.html" <<'HTML'
<!doctype html><html lang="en"><meta charset="utf-8"><title>My first EC2 server</title>
<body style="font-family:sans-serif;text-align:center;padding:15vh 1rem">
<h1>AWS Cloud pe aapka swagat hai</h1>
<p>Apache works. The website could not be downloaded from GitHub, so check REPO_URL.</p>
</body></html>
HTML
fi

chmod -R a+rX "$WEB_ROOT"
echo "=== Setup finished: $(date) ==="
