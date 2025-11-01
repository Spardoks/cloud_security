#########################
# KMS – симметричный ключ
#########################
resource "yandex_kms_symmetric_key" "bucket_key" {
  folder_id = var.folder_id

  name        = "bucket-encryption-key"
  description = "Ключ для SSE-KMS бакета с изображениями"
  # Алгоритм AES-256 (по-умолчанию)
  default_algorithm = "AES_256"
  # Срок жизни ключа – 10 лет (можно изменить)
  rotation_period = "87600h"   # 365*24h
}


#############################
# Object Storage
#############################
resource "yandex_storage_bucket" "bucket" {
  folder_id = var.folder_id
  bucket    = local.bucket_name

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        kms_master_key_id = yandex_kms_symmetric_key.bucket_key.id
        sse_algorithm     = "aws:kms"
      }
    }
  }

  # (Опционально) Включаем версионирование – удобно, если понадобится
  # откат к незашифрованной версии.
  versioning {
    enabled = true
  }

  depends_on = [
    yandex_kms_symmetric_key.bucket_key,
  ]
}

#############################
# Picture
#############################
resource "yandex_storage_object" "picture" {
  bucket = yandex_storage_bucket.bucket.id
  key    = local.image_file_name

  content = data.local_file.picture.content

  # Делаем объект публичным
  acl     = "public-read"

  depends_on = [
    yandex_storage_bucket.bucket,
  ]
}
