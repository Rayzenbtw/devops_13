#!/bin/bash
# Практична №13: одноразове налаштування.
#   bash setup_lab13.sh <URL репозиторію> <токен раннера>
# Що робить: перевіряє Docker/minikube/kubectl, вмикає кластер, ініціалізує git,
# кладе пайплайн у .github/workflows/ci.yml, встановлює і запускає self-hosted runner
# (у ~/actions-runner-lab13, у фоні), робить перший push — він запускає перший деплой.

REPO_URL="$1"; RUNNER_TOKEN="$2"
[ -z "$REPO_URL" ] || [ -z "$RUNNER_TOKEN" ] && { echo "Використання: bash setup_lab13.sh <URL репозиторію> <токен раннера>"; exit 1; }
cd "$(dirname "$0")"; ROOT="$PWD"
mkdir -p results

for t in git docker minikube kubectl curl; do
  command -v $t > /dev/null 2>&1 || { echo "Не знайдено $t (brew install minikube kubectl)"; exit 1; }
done
docker info > /dev/null 2>&1 || { echo "Docker не запущено."; exit 1; }

echo "== 1. Кластер minikube"
minikube status > /dev/null 2>&1 || minikube start --driver=docker
kubectl config use-context minikube > /dev/null
kubectl delete deployment dictionary --ignore-not-found > /dev/null 2>&1   # чистий старт тестового середовища

echo "== 2. Git-репозиторій"
[ -d .git ] || git init -b main > /dev/null
mkdir -p .github/workflows
[ -f ci-workflow.yml ] && mv ci-workflow.yml .github/workflows/ci.yml
git add -A
git commit -m "Add CD: deploy job to minikube" > /dev/null 2>&1 || true
git remote remove origin 2>/dev/null; git remote add origin "$REPO_URL"

echo "== 3. Self-hosted runner"
RUNNER_DIR="$HOME/actions-runner-lab13"
mkdir -p "$RUNNER_DIR" && cd "$RUNNER_DIR"
if [ ! -f ./config.sh ]; then
  V=$(curl -s https://api.github.com/repos/actions/runner/releases/latest | grep '"tag_name"' | sed -E 's/.*"v([^"]+)".*/\1/')
  ARCH=$( [ "$(uname -m)" = "arm64" ] && echo arm64 || echo x64 )
  echo "   завантаження actions-runner $V (osx-$ARCH)"
  curl -sL -o runner.tar.gz "https://github.com/actions/runner/releases/download/v$V/actions-runner-osx-$ARCH-$V.tar.gz"
  tar xzf runner.tar.gz && rm runner.tar.gz
fi
./config.sh --url "$REPO_URL" --token "$RUNNER_TOKEN" --unattended --replace --name lab13-mac --work _work
nohup ./run.sh > "$RUNNER_DIR/runner.log" 2>&1 &
echo $! > "$RUNNER_DIR/runner.pid"
sleep 5
tail -3 "$RUNNER_DIR/runner.log"
cd "$ROOT"

echo "== 4. Перший push → перший автоматичний деплой"
git push -u origin main
echo "== Готово. Пайплайн запущено: $REPO_URL/actions"
echo "   Раннер працює у фоні (лог: $RUNNER_DIR/runner.log). Зупинити: kill \$(cat $RUNNER_DIR/runner.pid)"
