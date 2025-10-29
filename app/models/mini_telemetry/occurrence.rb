module MiniTelemetry
  class Occurrence < ApplicationRecord
    belongs_to :error
  end
end
