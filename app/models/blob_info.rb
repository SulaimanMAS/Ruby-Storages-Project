class BlobInfo < ApplicationRecord
  enum :storage_type_id, { db: 1, aws: 2, local: 3, ftp: 4 }

  validates :path, :storage_type_id, presence: true
end
