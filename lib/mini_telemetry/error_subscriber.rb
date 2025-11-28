module MiniTelemetry
  class ErrorSubscriber
    def report(error, handled:, severity:, context:, source: nil)
      attrs = [
        error.class.name,
        error.message,
        error.backtrace.first
      ]

      fingerprint = Digest::SHA256.hexdigest attrs.join

      err = Error.find_or_initialize_by(fingerprint:)

      err.update(
        backtrace: error.backtrace.join("\n"),
        error_class: error.class.name,
        message: error.message,
        resolved_at: nil,
        severity:,
        source:
      )

      if context.include?(:controller)
        context = {
          params: context[:controller].params.as_json,
          session: context[:controller].session.as_json
        }
      end

      err.occurrences.create context:
    end
  end
end
