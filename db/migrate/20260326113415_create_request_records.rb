class CreateRequestRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :request_records do |t|
      t.string :idempotency_key
      t.string :status
      t.jsonb :payload
      t.jsonb :response
      t.string :error_message

      t.timestamps
    end
  end
end
