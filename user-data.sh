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

# ---- CHANGE THIS LINE: put your own name between the quotes ----
STUDENT_NAME="Your Name"

# Event details shown on your website
EVENT_NAME="Two-Day Hands-On AWS Workshop"
EVENT_TOPIC="Launch Your First EC2 Server & Host a Website"
EVENT_SPEAKER="Gangadhar Ure, Founder, CloudAdhar"
EVENT_DATE="29 December 2026, 10:00 AM to 12:00 PM"
EVENT_VENUE="Indira College of Engineering & Management, Pune"
EVENT_HOST="AWS Student Builder Group"

# The website to host (a public GitHub repo with a "website" folder)
REPO_URL="https://github.com/cloudadhar/my-first-aws-website.git"

# ---- No changes needed below this line ----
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
  retry apt-get install -y apache2 git curl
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
<h1>My first EC2 server is running!</h1>
<p>Apache works. The website could not be downloaded from GitHub, so check REPO_URL.</p>
</body></html>
HTML
fi

# 4. Ask AWS about this server, and save the answers for the website to show
IMDS="http://169.254.169.254/latest"
TOKEN=$(curl -s -m 5 -X PUT "$IMDS/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
meta() { curl -sf -m 5 -H "X-aws-ec2-metadata-token: $TOKEN" "$IMDS/meta-data/$1" || echo "unknown"; }

export STUDENT_NAME EVENT_NAME EVENT_TOPIC EVENT_SPEAKER EVENT_DATE EVENT_VENUE EVENT_HOST
INSTANCE_ID="$(meta instance-id)" \
INSTANCE_TYPE="$(meta instance-type)" \
REGION="$(meta placement/region)" \
ZONE="$(meta placement/availability-zone)" \
python3 - > "$WEB_ROOT/server-info.json" <<'PY'
import json, os
from datetime import datetime, timezone
e = os.environ
print(json.dumps({
    "name": e["STUDENT_NAME"],
    "instanceId": e["INSTANCE_ID"],
    "instanceType": e["INSTANCE_TYPE"],
    "region": e["REGION"],
    "zone": e["ZONE"],
    "readyAt": datetime.now(timezone.utc).isoformat(timespec="seconds"),
    "eventName": e["EVENT_NAME"],
    "eventTopic": e["EVENT_TOPIC"],
    "eventSpeaker": e["EVENT_SPEAKER"],
    "eventDate": e["EVENT_DATE"],
    "eventVenue": e["EVENT_VENUE"],
    "eventHost": e["EVENT_HOST"],
}, indent=2))
PY

chmod -R a+rX "$WEB_ROOT"
echo "=== Setup finished: $(date) ==="
