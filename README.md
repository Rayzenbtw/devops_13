# Словник DevOps — навчальний застосунок

Невеликий веб-застосунок (Python 3.12 + Flask) з веб-інтерфейсом і REST API,
який використовується як приклад коду в практичних роботах курсу «Вступ до DevOps».

## Запуск без Docker

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt -r requirements-dev.txt
pytest -v                      # тести
python app.py                  # http://localhost:8000
```

## Запуск у Docker

```bash
docker build -t dictionary-app .
docker run --rm -p 8000:8000 dictionary-app
```

## API

| Метод  | Шлях                 | Опис                                   |
|--------|----------------------|----------------------------------------|
| GET    | `/`                  | веб-інтерфейс                          |
| GET    | `/health`            | стан застосунку і сховища              |
| GET    | `/metrics`           | метрики Prometheus                     |
| GET    | `/api/words?q=...`   | список слів (з фільтром)               |
| GET    | `/api/words/<word>`  | визначення слова (404, якщо немає)     |
| POST   | `/api/words`         | `{"word": "...", "definition": "..."}` |
| DELETE | `/api/words/<word>`  | видалити слово                         |

## Змінні оточення

| Змінна           | Значення за замовчуванням | Призначення                              |
|------------------|---------------------------|------------------------------------------|
| `REDIS_HOST`     | —                         | якщо задано — дані зберігаються в Redis  |
| `REDIS_PORT`     | `6379`                    | порт Redis                               |
| `REDIS_PASSWORD` | —                         | пароль Redis                             |
| `APP_TITLE`      | `Словник DevOps`          | заголовок сторінки                       |
| `APP_VERSION`    | `1.0.0`                   | версія в інтерфейсі (видно після деплою) |
| `LOG_LEVEL`      | `INFO`                    | рівень логування (логи у форматі JSON)   |
