# dataops

A Data Engineering and CI/CD lab built on the [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

## Structure

| Path | Contents |
|---|---|
| `source-database/` | Simulated PostgreSQL source (OLTP) database, run with Docker Compose. See its [README](source-database/README.md). |
| `src/dataops/` | The project's Python package. |

## Prerequisites

- Docker with Docker Compose v2.
- [uv](https://docs.astral.sh/uv/) with Python 3.13.

## Getting started

1. Start the source database and load the data by following the [`source-database` README](source-database/README.md).
2. From the repository root, install the Python environment:

   ```sh
   uv sync
   ```

`docker compose` commands run inside `source-database/`, where `compose.yaml` lives; `uv` commands run from the repository root.
