# Falante

Anonymous Reddit-style clone. Server-side rendered with **Gleam**, **Lustre** (views only), **HTMX** (hx), and **Wisp**. Data in **XTDB 2.0** via Postgres wire protocol (postgleam).

## Run locally

1. Start XTDB (Postgres wire on 5432):

   ```sh
   docker compose up -d
   ```

2. Run the app:

   ```sh
   gleam run
   ```

3. Open http://127.0.0.1:8000

Optional env: `SECRET_KEY_BASE`, `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` (defaults: localhost, 5432, xtdb, xtdb, "").

## Development

```sh
gleam run   # Run the project (requires XTDB)
gleam test  # Run the tests
gleam build # Compile only
```

## Stack

- **HTTP**: Wisp + Mist
- **Views**: Lustre (SSR only; `element.to_string` / `to_document_string`)
- **Interactivity**: HTMX via [hx](https://hexdocs.pm/hx/)
- **Database**: XTDB 2.0 (Postgres wire), postgleam
