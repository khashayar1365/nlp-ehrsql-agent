require "httpx"
require "oj"

class GeminiClient
  MODEL = "gemini-2.5-flash"

  def initialize(api_key: Rails.application.credentials.dig(:gemini, :api_key))
    @api_key = api_key or raise "Missing Gemini API key"
  end

  def text_to_sql(question:, schema:)
    prompt = build_prompt(question: question, schema: schema)
    body = {
      contents: [
        { role: "user", parts: [{ text: prompt }] }
      ]
    }
    url = "https://generativelanguage.googleapis.com/v1/models/#{MODEL}:generateContent?key=#{@api_key}"
    resp = HTTPX.with(timeout: { operation_timeout: 30 }).post(url, json: body)
    unless resp.status == 200
      Rails.logger.error("Gemini error status=#{resp.status} body=#{resp.to_s.byteslice(0, 2000)}")
      raise "Gemini HTTP #{resp.status}"
    end
    data = Oj.load(resp.to_s)
    text = data.dig("candidates", 0, "content", "parts", 0, "text").to_s
    extract_sql(text)
  end

  private

  def build_prompt(question:, schema:)
    <<~PROMPT
    You convert natural language into a single SQLite-compatible SELECT SQL query.

    Rules:
    - Only SELECT queries. No INSERT/UPDATE/DELETE/DDL.
    - Use the provided schema ONLY.
    - Return just SQL in a fenced ```sql block. No explanation.

    Schema:
    #{schema}

    Question:
    #{question}

    Output:
    ```sql
    -- your SQL here
    ```

    Example Conversions:
    Q: list patients born before 1970
    A:
    ```sql
    SELECT first_name, last_name FROM patients WHERE birth_date < '1970-01-01';
    ```
    Q: list patients born between 1969 and 1970
    A:
    ```sql
    SELECT * FROM patients
    WHERE birth_date BETWEEN '1969-01-01' AND '1970-12-31';
    ```
    Q: list first_name, last_name, birth_date of patients born between 1969 and 1970
    A:
    ```sql
    SELECT first_name, last_name, birth_date
    FROM patients
    WHERE birth_date BETWEEN '1969-01-01' AND '1970-12-31';
    ```
    Q: list patients born between 1949 and 2024 and female
    A:
    ```sql
    SELECT *
    FROM patients
    WHERE birth_date BETWEEN '1949-01-01' AND '2024-12-31' AND sex = 'F'
    ```
        Q: list patients born between 1949 and 2024 and male
    A:
    ```sql
    SELECT *
    FROM patients
    WHERE birth_date BETWEEN '1949-01-01' AND '2024-12-31' AND sex = 'M'
    ```
    PROMPT
  end

  def extract_sql(text)
    if text =~ /```sql\s*(.*?)\s*```/m
      $1.strip
    else
      text.strip
    end
  end
end
