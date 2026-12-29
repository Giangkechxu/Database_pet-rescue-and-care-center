# Pet Rescue & Shelter Management Database

**A personal portfolio development based on a university group database assignment.**

A relational database project for a pet rescue and shelter center. It models
intake, pet profiles, shelter stays, care assignments, veterinary examinations,
vaccinations, adoption applications, handovers, post-adoption follow-up,
donations and expenses.

> **Attribution:** the initial schema, seed data, report and member query drafts
> originated from a five-person university assignment. This repository preserves
> those source materials and organizes/extends them as an individual portfolio
> project. It does not claim sole authorship of the original group deliverables.

## Current milestone

- [x] Organize database scripts and source materials.
- [x] Add a reproducible MySQL 8 Docker setup.
- [x] Select five representative SQL queries for the portfolio.
- [x] Document the query concepts and business purpose.
- [ ] Execute the scripts on MySQL 8 and record the actual validation output.
- [ ] Capture genuine query-result screenshots.
- [ ] Complete the data dictionary and business-rule test coverage.
- [ ] Build the application interface after the database milestone is verified.

## Technology

- MySQL 8.0
- SQL: joins, aggregation, nested queries, `EXISTS` / `NOT EXISTS`, window functions
- Docker Compose (optional reproducible local environment)
- phpMyAdmin or MySQL Workbench for inspection

## Repository layout

```text
.
├── database/
│   ├── 01_create_database.sql
│   ├── seed/                 # 02a–02d, import in order
│   ├── 03_validate_database.sql
│   └── schema/erd.png
├── queries/
│   └── portfolio_5_queries.sql
├── docs/
│   ├── DATABASE_OVERVIEW.md
│   ├── DEVELOPMENT_LOG.md
│   └── QUERY_CATALOG.md
├── screenshots/query-results/
├── reports/original_group_database_report.pdf
├── source/                   # original and converted group drafts
└── docker-compose.yml
```

## Run with Docker Compose

Requirements: Docker Desktop or Docker Engine with the Compose plugin.

```bash
docker compose up -d
```

The first initialization imports the schema and seed scripts in numbered order.
The MySQL server is exposed on `127.0.0.1:3307` with root password
`local_dev_password` for local development only. **Change this password before
using the setup beyond a local demo.**

Connect with:

- Host: `127.0.0.1`
- Port: `3307`
- User: `root`
- Password: `local_dev_password`
- Database: `TrungTamCuuTroThuCung_V3`

Then run `queries/portfolio_5_queries.sql` in MySQL Workbench or phpMyAdmin.
To reset the sample database, stop the stack and remove its volume:

```bash
docker compose down -v
docker compose up -d
```

Removing the volume deletes the local database contents.

## Run without Docker

1. Start MySQL 8.0.16+.
2. Import `database/01_create_database.sql`.
3. Import `database/seed/02a_seed_catalog_and_pets.sql`.
4. Import `02b_seed_shelter_care_medical.sql`, then `02c_seed_adoption_donations.sql`, then `02d_seed_expenses.sql`.
5. Run `database/03_validate_database.sql`.
6. Run `queries/portfolio_5_queries.sql`.

## Database overview

The supplied schema defines 23 relational tables and two views. The seed data
is simulated and intended for demonstration/coursework, not production use.
See [Database overview](docs/DATABASE_OVERVIEW.md) and the ER diagram at
`database/schema/erd.png`.

The original database package documents expected sample counts including 1,200
pets, 4,764 examinations, 15,725 expense records, 1,532 adoption applications,
1,150 donations and 585 handovers. Treat these as reference expectations until
the validation script has been executed successfully on your local server.

## SQL showcase

See [Query catalog](docs/QUERY_CATALOG.md). The five selected queries demonstrate
progression from filtering and sorting to aggregation, anti-joins, nested queries
and ranking. The earlier drafts remain under `source/` for provenance.

## Evidence and verification status

This repository does not include fabricated query outputs. Add screenshots under
`screenshots/query-results/` only after running the queries against the actual
MySQL database. The current environment used to prepare this repository did not
have a MySQL server available, so execution success and result row counts are
not claimed here.

## Roadmap

1. Verify schema and seed import on MySQL 8.
2. Review all integrity checks and query outputs.
3. Add screenshots and a data dictionary.
4. Develop the application interface and connect it to the database.

## License

No license has been assigned. Obtain agreement from the original group
contributors before publicly redistributing their work.
