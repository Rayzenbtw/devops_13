#!/bin/bash
# Практична №13: зафіксувати стан тестового середовища.   bash lab13_snapshot.sh <мітка>
# Пише results/<мітка>.txt і (пере)запускає port-forward: сторінка застосунку — http://localhost:8080
cd "$(dirname "$0")"; mkdir -p results
L="${1:-state}"; F="results/$L.txt"
kubectl rollout status deployment/dictionary --timeout=180s > /dev/null 2>&1
{
  echo '$ kubectl get deployment dictionary -o jsonpath={.spec.template.spec.containers[0].image}'
  kubectl get deployment dictionary -o jsonpath='{.spec.template.spec.containers[0].image}'; echo
  echo '$ kubectl get pods -l app=dictionary'; kubectl get pods -l app=dictionary
  echo '$ kubectl rollout history deployment/dictionary'; kubectl rollout history deployment/dictionary
} > "$F" 2>&1
[ -f results/.pf.pid ] && kill "$(cat results/.pf.pid)" 2>/dev/null
nohup kubectl port-forward svc/dictionary 8080:80 > /dev/null 2>&1 &
echo $! > results/.pf.pid
sleep 2
{ echo '$ curl -s http://localhost:8080/health'; curl -s http://localhost:8080/health; echo; } >> "$F"
cat "$F"
