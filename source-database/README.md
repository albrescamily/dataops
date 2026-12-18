# Olist — PostgreSQL Source Database

A simulated OLTP database for a Data Engineering and CI/CD lab. The split into six schemas is a teaching design, not Olist's official internal model.

| Schema | Tables |
|---|---|
| `reference` | `geolocation` |
| `crm` | `customers` |
| `catalog` | `products`, `category_translations` |
| `marketplace` | `sellers` |
| `sales` | `orders`, `order_items`, `order_reviews` |
| `billing` | `order_payments` |

The [schema documentation](database/source/README.md) has an ER diagram (Mermaid) and a description of every column. The same descriptions are stored in the database as comments.

## Structure

| In the project | In the container | Contents |
|---|---|---|
| `database/source/` | `/database` | `setup.sql`, `migrations/`, `seeds/`, `tests/`, schema docs (`README.md`) |
| `data/olist/` | `/data` | CSVs read by `COPY` |

## Prerequisites

- Docker with Docker Compose v2.
- The nine original CSVs from the [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), extracted into `data/olist/` (not versioned; see `.gitignore`).

Expected files:

- `olist_geolocation_dataset.csv`
- `olist_customers_dataset.csv`
- `product_category_name_translation.csv`
- `olist_products_dataset.csv`
- `olist_sellers_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_order_payments_dataset.csv`

## Quick start (schema + seed + tests in one transaction)

Every `docker compose` command in this README runs inside `source-database/`, where `compose.yaml` lives:

```sh
docker compose up -d --wait
docker compose exec -T source-database psql -U olist -d olist -v ON_ERROR_STOP=1 -f /database/setup.sql
```

## Alternative: run each phase separately

Do not run this after the full setup; it is meant for an empty database.

```sh
docker compose up -d --wait
docker compose exec -T source-database bash -c 'for file in /database/migrations/*.sql; do psql -U olist -d olist -v ON_ERROR_STOP=1 --single-transaction -f "$file" || exit 1; done'
docker compose exec -T source-database psql -U olist -d olist -v ON_ERROR_STOP=1 -f /database/seeds/001_load_data.sql
docker compose exec -T source-database psql -U olist -d olist -v ON_ERROR_STOP=1 -f /database/tests/001_validate_seed.sql
```

## Connection

Host `127.0.0.1`, port `5433`, database `olist`, user `olist`, password `olist` (local development only). Port 5433 avoids clashing with a local PostgreSQL on 5432; if it is taken, change the left side of the port mapping in `compose.yaml`.

## Validation

The quick start already checks the row counts of all nine tables and rolls back the whole transaction if any count is off. To check again later:

```sh
docker compose exec source-database psql -U olist -d olist -c "SELECT COUNT(*) FROM sales.orders;"
```

Expected: 99,441 orders; 1,550,922 rows across the nine tables. The tests assume the original CSVs, unfiltered and unmodified.

## Notes

- `COPY` reads files on the server side, that is, inside the container, under `/data`. The load uses explicit column lists in the original CSV field order.
- `review_id` is not unique, so reviews get a surrogate key. Zip code prefixes are not unique in geolocation. Products do not require a category translation.
- The scripts are meant for a first run only: there is no migration version tracking and the seeds are not idempotent. Running the setup twice on the same database fails.
- To rebuild the lab from scratch, `docker compose down -v` PERMANENTLY deletes the volume and all database data. Only use it if you really want to wipe the lab environment. Then run the quick start again.

## Troubleshooting

- `no configuration file provided: not found`: the command ran outside `source-database/`. Change into that folder, or run `docker compose -f source-database/compose.yaml ...` from the repository root.
- `service "source-database" is not running`: the container is stopped. Run `docker compose up -d --wait`.
- `relation "sales.orders" does not exist`: the setup has not run on this volume yet. Run the quick start; if the volume holds data from an earlier version, delete it first with `docker compose down -v`.
