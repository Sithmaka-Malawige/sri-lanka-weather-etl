# 🇱🇰 Sri Lanka Weather ETL (Local Pipeline)

A small end-to-end ETL pipeline that collects live weather data for 5 Sri Lankan cities,
transforms it with pandas, and loads it into MySQL for SQL analysis.

## 🏗️ Architecture

```
Open-Meteo API ──▶ Python (requests) ──▶ pandas ──▶ MySQL ──▶ SQL analysis (DBeaver)
   Extract            Extract             Transform     Load          Analyze
```

## 🛠️ Tech Stack

| Tool | Purpose |
|---|---|
| Postman | Test the API before writing code |
| Python + requests | Extract data from the REST API |
| pandas | Transform JSON into a table |
| SQLAlchemy + PyMySQL | Load data into MySQL (upsert) |
| MySQL 8 | Store the data |
| DBeaver | Run SQL queries and check the data |

## 🌍 Cities

Colombo, Kandy, Nuwara Eliya, Jaffna, Galle

## 🗄️ Database Schema

Table: `weather_db.weather_current`

| Column | Type | Notes |
|---|---|---|
| city | VARCHAR(50) | NOT NULL, part of primary key |
| time | DATETIME | NOT NULL, part of primary key (Asia/Colombo time) |
| interval_sec | INT | API update interval (900 = 15 minutes) |
| temperature_2m | DOUBLE | °C |
| relative_humidity_2m | TINYINT UNSIGNED | %, CHECK 0–100 |
| wind_speed_10m | DOUBLE | km/h |
| rain | DOUBLE | mm, CHECK >= 0 |
| timezone | VARCHAR(50) | Default 'Asia/Colombo' |
| loaded_at | TIMESTAMP | When the row was loaded or last updated |

**Data quality and reliability:**
- **Primary key `(city, time)`**: one row per city per time, so no duplicates.
- **CHECK constraints**: invalid humidity or negative rain is rejected by the database.
- **Idempotent load**: Python uses `INSERT ... ON DUPLICATE KEY UPDATE` (upsert), so running the pipeline again does not create duplicate rows.
- **Schema migration**: see `sql/schema_migration.sql` (backup, new table, data copy, atomic table swap, negative tests).

## ⚙️ How It Works

1. **Test** the API in Postman (params, timezone, fields).
2. **Extract** current weather for each city with `requests`, using `timeout` and `raise_for_status()`.
3. **Transform** the JSON into a pandas DataFrame, add `city` and `timezone` columns, and rename `interval` to `interval_sec`.
4. **Load** the rows into MySQL with an **upsert** (`INSERT ... ON DUPLICATE KEY UPDATE`). New rows are inserted and existing rows are updated, so each run builds time-series history without duplicates.
5. **Analyze** with SQL: unit conversion, `CASE` labels and `GROUP BY` summaries.

## 📁 Repository Structure

```
sri-lanka-weather-etl/
├── weather_etl_local.ipynb      # Extract, transform and load notebook
├── sql/
│   ├── schema_migration.sql     # Table schema, constraints and migration steps
│   └── analysis_queries.sql     # SQL analysis queries
├── requirements.txt
├── LICENSE
└── README.md
```

## 🔒 Security

The MySQL password is entered with `getpass` at runtime. It is never written in the code or saved in the notebook.

## ▶️ How to Run

```bash
pip install -r requirements.txt
jupyter notebook weather_etl_local.ipynb
```

1. Create the table first: run the `CREATE TABLE` part of `sql/schema_migration.sql` in MySQL.
2. Run the notebook cells in order and type your MySQL password when asked.

## 🧾 Sample Result (2026-12-23, 02:45 AM)

| City | Temp (°C) | Humidity (%) | Feel |
|---|---|---|---|
| Jaffna | 25.6 | 73 | Warm |
| Colombo | 24.9 | 80 | Cool |
| Galle | 24.8 | 96 | Cool |
| Kandy | 21.2 | 90 | Cool |
| Nuwara Eliya | 13.5 | 100 | Cool |

## 🚀 Next Steps

- [x] Add a primary key on (`city`, `time`) to stop duplicate rows
- [x] Replace append load with an idempotent upsert
- [ ] Schedule the pipeline every 15 minutes with Apache Airflow (Docker)
- [ ] Build a Power BI dashboard on top of `weather_db`

## 🔗 Related Project

Cloud version on AWS (S3, Lambda, Glue, Athena, Step Functions):
[aws-weather-data-pipeline](https://github.com/Sithmaka-Malawige/aws-weather-data-pipeline)