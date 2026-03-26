class ProcessRequestJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(record_id)
    record = RequestRecord.find(record_id)
    record.with_lock do
      Rails.logger.info "Processing RequestRecord ID: #{record.id}"
      return if record.completed? || record.processing? || record.cancelled?
      record.processing!
    end

    # simulate work
    sleep(5)

    if rand < 0.3
      Rails.logger.error "Failed RequestRecord ID: #{record.id}, Error: #{e.message}"
      raise "Random failure occurred"
    end

    result = {
      message: "Processed successfully",
      processed_at: Time.current
    }

    record.update!(
      status: 'completed',
      response: result
    )

    rescue => e
      record.update!(
        status: 'failed',
        error_message: e.message
      )
      raise e
  end
end