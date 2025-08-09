#!/bin/bash                                                                                                       

set -e

# Check for root privileges                                                                                       
if [ "$EUID" -ne 0 ]; then
  echo "❌ Please run this script as root"
  exit 1
fi

echo "🔄 Updating package lists..."
apt update

echo "📦 Installing packages: sudo, passwd, login..."
apt install -y sudo passwd login

# Make sure /usr/sbin is in PATH                                                                                  
if ! echo "$PATH" | grep -q "/usr/sbin"; then
  export PATH="$PATH:/usr/sbin"
  echo "✅ /usr/sbin temporarily added to PATH"
fi

# Confirm usermod exists                                                                                          
if [ ! -x /usr/sbin/usermod ]; then
  echo "❌ usermod not found at /usr/sbin/usermod. Aborting."
  exit 1
fi

# Prompt for user                                                                                                 
read -p "👤 Enter a username to add to the sudo group: " username

if [ -z "$username" ]; then
  echo "❌ No username entered. Aborting."
  exit 1
fi

# Check if user exists                                                                                            
if id "$username" &>/dev/null; then
  /usr/sbin/usermod -aG sudo "$username"
  echo "✅ User '$username' has been added to the sudo group."
else
  echo "❌ User '$username' does not exist."
  exit 1
fi

echo "🎉 Setup complete. '$username' can now use sudo after re-logging."