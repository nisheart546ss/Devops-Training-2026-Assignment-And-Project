#!/bin/bash
#!/bin/bash
echo "===== NGINX MANAGER ====="

echo "1. Checking nginx..."
if ! command -v nginx >/dev/null 2>&1
then
    echo "Nginx is not installed. Installing..."
    sudo apt update
    sudo apt install nginx -y
else
    echo "Nginx is already installed."
fi

echo "2. Starting nginx..."
sudo systemctl start nginx

echo "3. Nginx status:"
sudo systemctl status nginx --no-pager

echo "4. Website files:"
ls -l /var/www/html/

echo "5. Backing up index.html..."
if [ -f /var/www/html/index.html ]
then
    sudo cp /var/www/html/index.html /var/www/html/index.html.bak
fi

echo "6. Creating new index.html..."
sudo bash -c 'cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>My Website</title>
</head>
<body>
    <h1>Welcome to My Website</h1>
    <p>Nginx is working successfully!</p>
</body>
</html>
EOF'

echo "7. Reloading nginx..."
sudo systemctl reload nginx

echo "8. CPU and processes:"
top -bn1 | head -15

echo "9. Memory usage:"
free -h

echo "10. Disk usage:"
df -h

echo "11. Final nginx status:"
sudo systemctl status nginx --no-pager

echo "===== DONE ====="
