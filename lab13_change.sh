#!/bin/bash
# Практична №13: видима зміна -> commit -> push (деплой стартує автоматично).
cd "$(dirname "$0")"
sed -i '' 's|Навчальний застосунок для практичних робіт з DevOps|Версія розгорнута автоматично через CD|' templates/index.html
grep -n 'class="sub"' templates/index.html
git commit -am "Change subtitle (visible change for CD)"
git push
