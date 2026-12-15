#!/bin/bash
# Практична №13: відкат останнього релізу.
cd "$(dirname "$0")"; mkdir -p results
{
  echo '$ kubectl rollout history deployment/dictionary'; kubectl rollout history deployment/dictionary
  echo '$ kubectl rollout undo deployment/dictionary'; kubectl rollout undo deployment/dictionary
  echo '$ kubectl rollout status deployment/dictionary'; kubectl rollout status deployment/dictionary --timeout=180s
  echo '$ kubectl get deployment dictionary -o jsonpath={.spec.template.spec.containers[0].image}'
  kubectl get deployment dictionary -o jsonpath='{.spec.template.spec.containers[0].image}'; echo
  echo '$ kubectl rollout history deployment/dictionary'; kubectl rollout history deployment/dictionary
} > results/rollback.txt 2>&1
cat results/rollback.txt
bash lab13_snapshot.sh after_rollback > /dev/null
