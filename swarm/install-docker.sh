{{ source "common.ikt" }}

apt-get update -y
apt-get upgrade -y
apt-get install -y jq

wget -qO- https://get.docker.com/ | sh

# The docker group may not exist immediately after install; retry for a bit.
for i in 1 2 3 4 5; do sudo usermod -aG docker {{ ref "/local/docker/user" }} && break || sleep 2; done

# For Upstart ONLY (pre- Ubuntu 15.04)
if [ -d "/var/log/upstart" ]; then
    # Upstart
    echo DOCKER_OPTS=\"-H tcp://0.0.0.0:4243 -H unix:///var/run/docker.sock\" >> /etc/default/docker
    service docker restart
else
    # Systemd
    sed -i -e 's@ExecStart=/usr/bin/dockerd -H fd://@ExecStart=/usr/bin/dockerd -H fd:// -H tcp://0.0.0.0:4243@g' /lib/systemd/system/docker.service
    systemctl daemon-reload
    service docker restart
fi

echo "Wait for Docker to come up"
sleep 10
