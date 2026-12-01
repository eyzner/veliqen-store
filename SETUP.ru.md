# Как запустить магазин (для владельца)

**Проще всего — скриптом** на компьютере с Ubuntu: `bash PUBLISH.sh` из этой папки. Он поставит GitHub CLI,
поможет войти, создаст репозиторий, включит Pages и права автопубликации и спросит Client ID для входа из лаунчера.
Перед каждым изменением на GitHub спрашивает. Ниже — то же самое вручную.

1. **Репозиторий.** На GitHub создай публичный репозиторий `veliqen-store` (у себя или в организации, например
   `veliqen`). Залей в него эту папку:
   ```bash
   cd veliqen-store
   git init -b main && git add -A && git commit -m "VELIQEN Store"
   git remote add origin https://github.com/ВЛАДЕЛЕЦ/veliqen-store.git
   git push -u origin main
   ```
2. **Pages.** Settings → Pages → Source: **GitHub Actions**. После первого запуска `publish` каталог будет
   по адресу `https://ВЛАДЕЛЕЦ.github.io/veliqen-store/`.
3. **Права Actions.** Settings → Actions → General → Workflow permissions: **Read and write permissions**.
   Не включай защиту ветки main с обязательным ревью — иначе автопубликация не сможет слить pull request.
4. **Вход для публикации.** GitHub → Settings → Developer settings → OAuth Apps → New OAuth App:
   - Application name: `VELIQEN Store`
   - Homepage URL и Authorization callback URL: `https://ВЛАДЕЛЕЦ.github.io/veliqen-store/`
   - отметь **Enable Device Flow**, создай. Секрет (Client secret) **не нужен и не создавай его**.
   Скопируй **Client ID** в `store.json` (`"clientId"`), там же поправь `"repo": "ВЛАДЕЛЕЦ/veliqen-store"`.
   Закоммить и запушь — `publish` выложит новый `store.json`.
5. **Адрес в лаунчере.** По умолчанию лаунчер смотрит `https://veliqen.github.io/veliqen-store/`. Если владелец
   другой, поменяй `store.url` в `style.toml` лаунчера (или попроси Shepard), или пересобери с другим значением
   по умолчанию (`Style.STORE_URL`).

`tools/owl.jar` — проверка и сборка каталогов из исходников VELIQEN Launcher (`./gradlew :owl:owlJar`,
файл `owl/build/cli/owl.jar`). Обновляй его вместе с лаунчером, когда язык AIZ получает новые возможности.
