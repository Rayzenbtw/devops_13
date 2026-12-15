#!/bin/bash
# Практична №13 повністю автоматично:
#   bash run_lab13.sh <URL репозиторію> <токен раннера>
# 1) налаштування + перший push -> перший деплой; 2) знімок «до»; 3) видима зміна + push -> автоматичний деплой;
# 4) знімок «після»; 5) rollout undo -> знімок «після відкату».
# Між кроками скрипт чекає на файл results/.go_<крок> (його створює Claude після скриншоту; максимум 15 хв).
REPO_URL="$1"; RUNNER_TOKEN="$2"
[ -z "$REPO_URL" ] || [ -z "$RUNNER_TOKEN" ] && { echo "Використання: bash run_lab13.sh <URL репозиторію> <токен раннера>"; exit 1; }
cd "$(dirname "$0")"; mkdir -p results; rm -f results/.go_* results/.ready_*

wait_deploy() {   # чекає, доки CI розгорне коміт HEAD (анотація change-cause = "deploy <sha7>")
  local sha; sha=$(git rev-parse --short=7 HEAD)
  echo "   чекаю, поки пайплайн розгорне $sha (стежити: $REPO_URL/actions)"
  for i in $(seq 1 120); do
    [ "$(kubectl get deployment dictionary -o jsonpath='{.metadata.annotations.kubernetes\.io/change-cause}' 2>/dev/null)" = "deploy $sha" ] && break
    sleep 5
  done
  kubectl rollout status deployment/dictionary --timeout=180s
}
pause_for() {     # сигнал Claude: можна знімати; чекаємо на results/.go_<крок>
  touch "results/.ready_$1"
  echo "   >>> стан «$1» готовий: http://localhost:8080 — чекаю, поки Claude зробить скриншоти"
  for i in $(seq 1 180); do [ -f "results/.go_$1" ] && break; sleep 5; done
}

echo "######## 1. Налаштування і перший деплой"
bash setup_lab13.sh "$REPO_URL" "$RUNNER_TOKEN" 2>&1 | tee results/00_setup.txt
wait_deploy
bash lab13_snapshot.sh before
pause_for before

echo "######## 2. Видима зміна -> push -> автоматичний деплой"
bash lab13_change.sh 2>&1 | tee results/01_change.txt
wait_deploy
bash lab13_snapshot.sh after
pause_for after

echo "######## 3. Відкат"
bash lab13_rollback.sh
pause_for after_rollback

tail -30 "$HOME/actions-runner-lab13/runner.log" > results/02_runner_log.txt 2>&1
touch results/.ready_done
echo "######## Готово. Результати в results/."
echo "   Зупинити раннер: kill \$(cat ~/actions-runner-lab13/runner.pid);  port-forward: kill \$(cat results/.pf.pid)"
