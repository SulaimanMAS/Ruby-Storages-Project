class CreateBlobInfos < ActiveRecord::Migration[8.0]
  def change
    create_table :blob_infos, id: false do |t|
      t.string :id, primary_key: true
      t.string :path
      t.integer :size
      t.integer :storageTypeId

      t.timestamps
    end
  end
end
