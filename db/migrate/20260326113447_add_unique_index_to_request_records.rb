class AddUniqueIndexToRequestRecords < ActiveRecord::Migration[8.1]
  def change
    add_index :request_records, :idempotency_key, unique: true
  end
end
