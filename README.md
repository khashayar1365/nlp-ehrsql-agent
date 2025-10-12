# 🧠 NLP → SQL Agent for Synthetic EHR Data

Convert **natural language** queries into **SQL** against a synthetic healthcare database using **Gemini 2.5 Flash** and **Ruby on Rails 8**.

---

## 🚀 Overview
This demo shows how to:
- Load realistic patient data from **Synthea** (open-source EHR generator)
- Use **Gemini AI** to turn natural questions into **SQL queries**
- Execute the SQL safely and return results as JSON
- Display results in a minimal browser UI (`sql.html`)

---

## 🧩 Tech Stack
- **Language:** Ruby 3.3  
- **Framework:** Rails 8 (API mode)  
- **Database:** SQLite (for simplicity; supports PostgreSQL)  
- **AI Model:** Gemini 2.5 Flash via REST API  
- **Frontend:** Static HTML + Fetch API

---

## ⚙️ Prerequisites
- Linux or macOS (Ubuntu preferred)
- `rbenv` (to manage Ruby)
- SQLite client library
- Node.js (for Rails runtime)
- A free **Gemini API key** ([https://aistudio.google.com/app/apikey](https://aistudio.google.com/app/apikey))

---

## 🧰 Setup (first time)

# 1. Install system dependencies (Ubuntu)
```bash
sudo apt update
sudo apt install -y build-essential libssl-dev zlib1g-dev libreadline-dev libyaml-dev \
  libxml2-dev libxslt1-dev libffi-dev libgdbm-dev sqlite3 libsqlite3-dev nodejs npm
```
# 2. Install Ruby 3.3 via rbenv
```bash
rbenv install 3.3.9
rbenv global 3.3.9
```

# 3. Clone the repository
```bash
git clone https://github.com/<your-username>/nlp-ehrsql-agent.git
cd nlp-ehrsql-agent
```
# 4. Install gems
```bash
bundle install
```
# 5. Prepare the database
```bash
bin/rails db:prepare
````

---

## 🔑 Configure Gemini API Key

Open encrypted Rails credentials and add your key:

```bash
export VISUAL="code --wait"   # or: export EDITOR="nano"
bin/rails credentials:edit
```

Paste this snippet:

```yaml
gemini:
  api_key: "YOUR_API_KEY_HERE"
```

Save and close.
Rails stores it securely in `config/credentials.yml.enc` — **do not commit `config/master.key`.**

---

## 💾 Load Synthetic EHR Data

Download and import **Synthea** sample data:

```bash
mkdir -p data/synthea
cd data/synthea
wget https://synthetichealth.github.io/synthea-sample-data/downloads/synthea_sample_data_csv_apr2020.zip
unzip synthea_sample_data_csv_apr2020.zip
cd -  # back to repo root

# Import patients into SQLite
bin/rails "synthea:import_patients[data/synthea/csv/patients.csv]"

# Quick check
bin/rails runner "puts Patient.count"
```

✅ After this step, your local SQLite database (`db/development.sqlite3`) contains patient data.

---

## ▶️ Run the Application

```bash
bin/rails s
```

Then open:

```
http://localhost:3000/sql.html
```

Type something like:

> list first name, last name, birth date of patients born before 1970

…and click **Run** to see the generated SQL and results.

---

## 🔍 API Endpoints

| Endpoint           | Method | Description                              |
| ------------------ | ------ | ---------------------------------------- |
| `/api/v1/health`   | GET    | Simple health check                      |
| `/api/v1/patients` | GET    | List or filter patients                  |
| `/api/v1/sql`      | POST   | Text-to-SQL conversion + query execution |
| `/sql.html`        | GET    | Minimal UI frontend                      |

---

## 💡 Demo Queries

Try these in `sql.html`:

* `list first_name, last_name of patients born before 1970`
* `show birth_date and city of all female patients`
* `list first_name, last_name, birth_date of patients born between 1969 and 1970`
* `count number of patients born after 1980`
* `show all patients where race is Asian and gender is female`

---

## 🧠 How It Works

1. **Rails controller** receives a natural-language question.
2. **GeminiClient** builds a prompt with schema + examples and calls the Gemini API.
3. **Gemini** returns an SQL `SELECT` statement.
4. The backend validates, executes, and returns JSON results.
5. **`sql.html`** displays SQL and a result grid.

---

## 🧱 Local Database

By default, the app uses SQLite (`db/development.sqlite3`) — automatically created when you run:

```bash
bin/rails db:prepare
```

You can inspect it manually:

```bash
sqlite3 db/development.sqlite3
sqlite> .tables
sqlite> SELECT COUNT(*) FROM patients;
```

To switch to Postgres or MySQL, just update `config/database.yml`.

---

## 🔒 Security & Safety

* Only `SELECT` statements are allowed.
* Multi-query (`;`) or `UPDATE/DELETE/DDL` commands are blocked.
* API key is stored in encrypted credentials.

---

## 🧠 Troubleshooting

| Symptom                       | Fix                                          |
| ----------------------------- | -------------------------------------------- |
| `Gemini HTTP 404`             | Model ID outdated — use `gemini-2.5-flash`   |
| `PendingMigrationError`       | Run `bin/rails db:migrate`                   |
| `A server is already running` | Remove PID: `rm -f tmp/pids/server.pid`      |
| `Internal Server Error`       | Check logs: `tail -n 50 log/development.log` |

---

## 🧾 .gitignore (important additions)

```
# Local datasets & credentials
data/
config/master.key
```

Rails already ignores `.bundle/`, `log/`, `tmp/`, and `db/*.sqlite3`.

---

## 💡 Next Steps

* Save query history (`question`, `sql`, `row_count`)
* Add authentication
* Swap SQLite → Postgres
* Dockerize for easy deployment

---

**Author:** Khashayar Shamsolkotabi
**License:** MIT
