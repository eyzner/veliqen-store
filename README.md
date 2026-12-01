# Магазин VELIQEN

Виджеты, приложения AIZ и темы для VELIQEN Launcher. Публиковать может любой, у кого есть аккаунт GitHub;
скачивать — любой, прямо из лаунчера (меню рабочего стола → «Магазин»).

## Как опубликовать
**Из лаунчера** (проще всего): Магазин → «Опубликовать своё» → «Войти через GitHub» (лаунчер покажет код,
его вводишь на github.com/login/device) → выбрать свой виджет, приложение или тему → «Опубликовать».
Лаунчер сам сделает копию магазина у тебя на GitHub и отправит pull request.

**Вручную:** fork → добавь файлы в свою папку → pull request.

| Что | Где | Что внутри |
|---|---|---|
| Виджет | `widgets/<твой логин>/<имя>/` | `widget.aiz`, по желанию `preview.png` |
| Приложение | `apps/<твой логин>/<имя>/` | `app.aiz`, по желанию `preview.png` |
| Тема | `themes/<твой логин>/<имя>/` | `theme.toml`, `colors.toml`, `backgrounds/*.jpg/png/webp` (1–8), по желанию `preview.*` |

Имена — латиница в нижнем регистре, цифры и дефис. Логин — твой логин на GitHub в нижнем регистре.

## Что проверяется автоматически
Проверка запускается на каждый pull request (GitHub Actions, `.github/workflows/check.yml`). Прошло — pull request
сливается сам и через пару минут появляется в магазине у всех. Не прошло — в pull request придёт комментарий с тем,
что исправить.

- Публикуешь только в свою папку (по логину GitHub) и только файлы виджета, приложения или темы.
- `.aiz` компилируется; в `meta` есть описание (10–200 символов), версия и лицензия; размер до 1 МБ.
- Команды, которые виджет собирает из своих значений, должны быть в кавычках через `sh()` (иначе это дыра).
  Рискованные команды (скачать и запустить, удалить рекурсивно, sudo, чтение ключей…) не запрещены, но
  перечисляются в отчёте и в лаунчере перед установкой.
- Тема — только данные: `theme.toml` (name, description, version, license), `colors.toml` только строки
  `ключ = "#rrggbb"` (и mode = light/dark), картинки проверяются по содержимому; до 8 МБ на картинку и 32 МБ на тему.
- Обновление — та же папка с большей версией.

Лаунчер перед установкой показывает, что виджет или приложение сможет делать: команды Linux, пакеты, риски.
Тема ничего не запускает.

## Модерация
Публикация идёт без ручного одобрения. Владелец магазина может:
- удалить что угодно (удалить папку в main);
- запретить автору публикацию: логин в `blocked.txt`;
- разбирать жалобы: в лаунчере есть «Пожаловаться», это issue по шаблону `report`.

---

# VELIQEN Store

Widgets, AIZ apps and themes for VELIQEN Launcher. Anyone with a GitHub account can publish; anyone can download,
from the launcher (home menu → Store).

**Publishing from the launcher:** Store → Publish yours → Sign in with GitHub (type the code it shows at
github.com/login/device) → pick your widget, app or theme → Publish. The launcher forks the store on your account
and opens the pull request. **By hand:** fork, add your files under your own folder, open a pull request.

The check (`.github/workflows/check.yml`) runs on every pull request: you publish in your own folder only
(`widgets|apps|themes/<your login>/<name>/`), `.aiz` files must compile with a description, version and license,
themes are data only (theme.toml, colors.toml with `key = "#rrggbb"` lines, 1–8 pictures). When it passes the pull
request is merged at once and the store publishes it within minutes; when it fails, a comment says what to fix.
The store's owner can remove anything, block a login in `blocked.txt`, and handle reports (the `report` issue form).

## Stars and reviews

Anyone signed in to GitHub can rate an item from the launcher: one comment per person in the store's issue titled
`Review: <kind>:<id>`, whose first line is the stars (`4/5`). The launcher writes and edits that comment itself.
Each login counts once (its latest comment); the author's own, bots' and `blocked.txt` logins don't count.
`publish` turns them into `ratings.json` and `reviews/` on every such comment. To remove an abusive review,
delete its comment (or block the login).
