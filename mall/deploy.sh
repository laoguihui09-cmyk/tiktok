#!/bin/bash
# ============================================================
# 部署脚本：重建 mall 镜像、重启容器、（可选）执行 DDL
# 用法（在服务器上把整个 mall/ 目录传过去后）:
#   cd /path/to/SH/mall
#   chmod +x deploy.sh
#   ./deploy.sh                              # 仅重建镜像 + 重启容器
#   ./deploy.sh --ddl                        # 同时执行 DDL（需要下面 4 个环境变量或参数）
#
# DDL 模式额外参数（任选其一）：
#   环境变量:  DB_HOST DB_PORT DB_USER DB_PASS DB_NAME
#   命令行:    ./deploy.sh --ddl --host 127.0.0.1 --port 3306 --user root --pass xxx --db mall
# ============================================================
set -euo pipefail

cd "$(dirname "$0")"

RUN_DDL=0
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-root}"
DB_PASS="${DB_PASS:-}"
DB_NAME="${DB_NAME:-mall}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ddl)  RUN_DDL=1; shift ;;
    --host) DB_HOST="$2"; shift 2 ;;
    --port) DB_PORT="$2"; shift 2 ;;
    --user) DB_USER="$2"; shift 2 ;;
    --pass) DB_PASS="$2"; shift 2 ;;
    --db)   DB_NAME="$2"; shift 2 ;;
    *) echo "未知参数: $1"; exit 1 ;;
  esac
done

echo "==> [1/4] 校验关键文件"
need_files=(
  "WEB-INF/classes/project/onlinechat/OnlineChatMessage.class"
  "WEB-INF/classes/project/onlinechat/internal/OnlineChatMessageServiceImpl.class"
  "WEB-INF/classes/project/onlinechat/OnlineChatMessageService.class"
  "WEB-INF/classes/project/web/admin/NewAdminOnlineChatController.class"
  "WEB-INF/classes/project/onlinechat/mapping/OnlineChatMessage.hbm.xml"
  "api/WEB-INF/classes/project/onlinechat/OnlineChatMessage.class"
  "api/WEB-INF/classes/project/onlinechat/internal/OnlineChatMessageServiceImpl.class"
  "api/WEB-INF/classes/project/web/api/NewOnlineChatController.class"
  "api/WEB-INF/classes/project/onlinechat/mapping/OnlineChatMessage.hbm.xml"
  "admin/online_chat_new.jsp"
  "Dockerfile"
)
for f in "${need_files[@]}"; do
  if [[ ! -f "$f" ]]; then
    echo "缺少文件: $f"
    exit 1
  fi
done
echo "    OK"

if [[ "$RUN_DDL" == "1" ]]; then
  echo "==> [2/4] 执行 DDL（如列已存在会跳过）"
  if ! command -v mysql >/dev/null 2>&1; then
    echo "未找到 mysql 客户端，请先安装或在容器内执行 DDL。"
    exit 1
  fi
  MY="mysql -h$DB_HOST -P$DB_PORT -u$DB_USER ${DB_PASS:+-p$DB_PASS} -N -B $DB_NAME"
  add_col () {
    local col="$1" def="$2"
    local exist
    exist=$(eval $MY -e "\"SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='$DB_NAME' AND TABLE_NAME='T_ONLINECHAT_MESSAGE' AND COLUMN_NAME='$col';\"")
    if [[ "$exist" == "0" ]]; then
      echo "    ADD COLUMN $col"
      eval $MY -e "\"ALTER TABLE T_ONLINECHAT_MESSAGE ADD COLUMN \`$col\` $def;\""
    else
      echo "    SKIP   $col (已存在)"
    fi
  }
  add_col "DELETE_STATUS" "int(11) NOT NULL DEFAULT 0"
  add_col "READ_STATUS"   "int(11) NOT NULL DEFAULT 0"
  add_col "RECALL_STATUS" "int(11) NOT NULL DEFAULT 0"
  add_col "IP"            "varchar(64) NULL"
else
  echo "==> [2/4] 跳过 DDL（如线上库未加列，请先手动 ALTER 或加 --ddl）"
fi

echo "==> [3/4] 重建 docker 镜像"
docker build --no-cache -t mall -f ./Dockerfile .

echo "==> [4/4] 重启 mall 容器"
if docker ps -a --format '{{.Names}}' | grep -qx mall; then
  docker rm -f mall >/dev/null
fi
# 优先用 docker compose 启动（若上层目录有 docker-compose.yaml）
COMPOSE_FILE=""
if [[ -f "../docker-compose.yaml" ]]; then COMPOSE_FILE="../docker-compose.yaml"; fi
if [[ -f "./docker-compose.yaml" ]]; then COMPOSE_FILE="./docker-compose.yaml"; fi

if [[ -n "$COMPOSE_FILE" ]] && command -v docker >/dev/null 2>&1; then
  if docker compose version >/dev/null 2>&1; then
    docker compose -f "$COMPOSE_FILE" up -d mall
  elif command -v docker-compose >/dev/null 2>&1; then
    docker-compose -f "$COMPOSE_FILE" up -d mall
  else
    docker run -d --name mall --network host --restart always \
      -e TZ=America/New_York \
      -v /root/volumes/images:/usr/local/tomcat/webapps/project/images \
      mall
  fi
else
  docker run -d --name mall --network host --restart always \
    -e TZ=America/New_York \
    -v /root/volumes/images:/usr/local/tomcat/webapps/project/images \
    mall
fi

echo
echo "完成。查看日志: docker logs -f --tail=200 mall"
