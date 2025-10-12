module V1
  class PatientsController < ApplicationController
    DEFAULT_PAGE = 1
    DEFAULT_PAGE_SIZE = 10
    MAX_PAGE_SIZE = 100

    def index
      scope = Patient.all
      scope = scope.where(sex: params[:sex]) if params[:sex].present?

      if (d = parse_date(params[:born_before]))
        scope = scope.where("birth_date < ?", d)
      end
      if (d = parse_date(params[:born_after]))
        scope = scope.where("birth_date > ?", d)
      end

      page   = (params[:page] || DEFAULT_PAGE).to_i
      size   = [(params[:page_size] || DEFAULT_PAGE_SIZE).to_i, MAX_PAGE_SIZE].min
      offset = (page - 1) * size

      patients = scope.order(id: :asc).offset(offset).limit(size)
      render json: { page: page, page_size: size, total: scope.count, items: patients }
    end

    def show
      patient = Patient.find(params[:id])
      render json: patient
    end

    def by_mrn
      patient = Patient.find_by!(mrn: params[:mrn])
      render json: patient
    end

    private

    def parse_date(str)
      return nil if str.blank?
      Date.iso8601(str)
    rescue ArgumentError, TypeError
      nil
    end
  end
end
