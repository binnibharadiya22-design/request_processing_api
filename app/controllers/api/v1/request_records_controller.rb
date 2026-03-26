class Api::V1::RequestRecordsController < ApplicationController
  def create
    idempotency_key = request.headers['Idempotency-Key']
    return render json: { error: 'Idempotency-Key header missing' }, status: :bad_request if idempotency_key.blank?
    record = RequestRecord.find_by(idempotency_key: idempotency_key)
    if record
      render json: format_response(record), status: :ok
    end
    record = RequestRecord.create!(
      idempotency_key: idempotency_key,
      status: 'pending',
      payload: request_params
    )
    ProcessRequestJob.perform_later(record.id)
    render json: format_response(record), status: :accepted
    rescue ActiveRecord::RecordNotUnique
      # Handles race condition (very important)
      record = RequestRecord.find_by(idempotency_key: idempotency_key)
      render json: format_response(record), status: :ok
    end

  def show
    record = RequestRecord.find(params[:id])
    render json: format_response(record)
  end

  def cancel
    record = RequestRecord.find(params[:id])
    if record.completed?
      return render json: { error: 'Cannot cancel completed request' }, status: :unprocessable_entity
    end
    record.update!(status: 'cancelled')
    render json: { message: 'Request cancelled successfully' }
  end

  def format_response(record)
    {
      id: record.id,
      status: record.status,
      payload: record.payload,
      response: record.response,
      error: record.error_message,
      created_at: record.created_at
    }
  end

  private

  def request_params
    params.permit(:data)
  end
end