module V1
  class HealthController < ApplicationController
    def ping
      render json: { status: "ok" }
    end
  end
end