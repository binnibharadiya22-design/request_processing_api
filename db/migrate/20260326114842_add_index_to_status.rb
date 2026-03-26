class AddIndexToStatus < ActiveRecord::Migration[8.1]
  def change
    add_index :request_records, :status
  end
end
