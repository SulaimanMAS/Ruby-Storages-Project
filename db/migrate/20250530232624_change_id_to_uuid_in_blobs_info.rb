class ChangeIdToUuidInBlobsInfo < ActiveRecord::Migration[8.0]
  def change
    enable_extension 'pgcrypto'
    drop_table :blob_infos
    create_table :blob_infos, id: :uuid do |t|
      t.string :name, null: false
      t.string :path, null: false
      t.integer :size, null: false
      t.integer :storage_type_id, null: false

      t.timestamps
    end
    add_index :blob_infos, :name, unique: true
  end
end
