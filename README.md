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
| SQLAlchemy + PyMySQL | Load data into MySQL |
| MySQL 8 | Store the data |
| DBeaver | Run SQL queries and check the data |

## 🌍 Cities

Colombo, Kandy, Nuwara Eliya, Jaffna, Galle

## 📊 Data Collected

| Column | Unit |
|---|---|
| `time` | Asia/Colombo time |
| `temperature_2m` | °C |
| `relative_humidity_2m` | % |
| `wind_speed_10m` | km/h |
| `rain` | mm |
| `city`, `timezone` | text |

## ⚙️ How It Works

1. **Test** the API in Postman (params, timezone, fields).
2. **Extract** current weather for each city with `requests`, using `timeout` and `raise_for_status()`.
3. **Transform** the JSON into a pandas DataFrame and add `city` and `timezone` columns.
4. **Load** the rows into MySQL with `to_sql(if_exists="append")`, so each run adds new rows (time-series history).
5. **Analyze** with SQL: unit conversion, `CASE` labels and `GROUP BY` summaries.

## 🔒 Security

The MySQL password is entered with `getpass` at runtime. It is never written in the code or saved in the notebook.

## ▶️ How to Run

```bash
pip install -r requirements.txt
jupyter notebook weather_etl_local.ipynb
```

Run the cells in order and type your MySQL password when asked.

## 🧾 Sample Result (2026-12-23, 02:45 AM)

| City | Temp (°C) | Humidity (%) | Feel |
|---|---|---|---|
| Jaffna | 25.6 | 73 | Warm |
| Colombo | 24.9 | 80 | Cool |
| Galle | 24.8 | 96 | Cool |
| Kandy | 21.2 | 90 | Cool |
| Nuwara Eliya | 13.5 | 100 | Cool |

## 🚀 Next Steps

- [ ] Add a primary key on (`city`, `time`) to stop duplicate rows
- [ ] Schedule the pipeline every 15 minutes with Apache Airflow (Docker)
- [ ] Build a Power BI dashboard on top of `weather_db`

## 🔗 Related Project

Cloud version on AWS (S3, Lambda, Glue, Athena, Step Functions):
[aws-weather-data-pipeline](https://github.com/Sithmaka-Malawige/aws-weather-data-pipeline.git)