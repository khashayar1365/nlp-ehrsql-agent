module V1
  class SqlController < ApplicationController
    MAX_ROWS = 25

    def create
      q = params.require(:question).to_s.strip
      q.gsub!(/\bbetween\s+(\d{4})\s+and\s+(\d{4})\b/i) do
        y1, y2 = [$1.to_i, $2.to_i].minmax
        "between #{y1}-01-01 and #{y2}-12-31"
      end
      q.gsub!(/\bborn\b/i, "birth_date")
      Rails.logger.info("[/api/v1/sql] normalized_q=#{q.inspect}")

      return render json: { error: "empty_question" }, status: :unprocessable_entity if q.empty?

      schema = schema_text
      sql = GeminiClient.new.text_to_sql(question: q, schema: schema)
      sql = sql.to_s.sub(/;+\s*\z/, "")

      return render json: { error: "empty_sql", question: q, sql: sql }, status: :unprocessable_entity if sql.blank?

      return render(json: { error: "no_semicolons", question: q, sql: sql }, status: :unprocessable_entity) if sql.include?(";")
      unless sql.strip =~ /\ASELECT\b/i
        return render json: { error: "only_select_allowed", question: q, sql: sql }, status: :unprocessable_entity
      end

      rows = exec_sql(sql)
      render json: { question: q, sql: sql, rows: rows }
    rescue => e
      Rails.logger.error("[/api/v1/sql] #{e.class}: #{e.message}")
      render json: { error: "internal_error" }, status: :internal_server_error
    end

    private

    def schema_text
      cols = Patient.columns_hash.map { |name, col| "  #{name} #{col.sql_type}" }.join("\n")
      <<~S
      Table: patients
      Columns:
      #{cols}
      S
    end

    def exec_sql(sql)
      res = ActiveRecord::Base.connection.exec_query("#{sql} LIMIT #{MAX_ROWS}")
      res.to_a
    end
  end
end
