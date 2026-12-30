#!/bin/bash
# 容器启动入口：保证 moodledata 目录存在且归 www-data，然后执行实际命令
set -e
mkdir -p /var/moodledata
chown -R www-data:www-data /var/moodledata
exec "$@"
