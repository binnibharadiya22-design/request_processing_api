class RequestRecord < ApplicationRecord
  validates :idempotency_key, presence: true, uniqueness: true
  validates :status, presence: true

  enum status: {
    pending: 'pending',
    processing: 'processing',
    completed: 'completed',
    failed: 'failed',
    cancelled: 'cancelled'
  }
end