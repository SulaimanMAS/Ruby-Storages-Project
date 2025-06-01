class CreateBlobStorages < ActiveRecord::Migration[8.0]
  def change
    create_table :blob_storage, id: :uuid do |t|
      t.string :data, null: false

      t.timestamps
    end
  end
end
